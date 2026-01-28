# =========================================================
# 1. Imports & Setup
# =========================================================
import os
import torch
import torch.nn as nn
import torch.optim as optim
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader
from sklearn.metrics import classification_report, confusion_matrix, roc_auc_score
import numpy as np
from tqdm import tqdm
from torch.utils.data import ConcatDataset

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
print("Using device:", device)

# =========================================================
# 2. Paths
# =========================================================
BATCH_SIZE = 32
IMG_SIZE = 224
NUM_EPOCHS = 25
LR = 1e-4

# =========================================================
# 3. Data Augmentation
# =========================================================
train_transforms = transforms.Compose([
    transforms.Resize((IMG_SIZE, IMG_SIZE)),
    transforms.RandomHorizontalFlip(p=0.5),
    transforms.RandomRotation(10),
    transforms.ColorJitter(
        brightness=0.3,
        contrast=0.3,
        saturation=0.3,
        hue=0.05
    ),
    transforms.RandomResizedCrop(IMG_SIZE, scale=(0.8, 1.0)),
    transforms.GaussianBlur(kernel_size=3, sigma=(0.1, 2.0)),
    transforms.ToTensor(),
    transforms.Normalize(
        mean=[0.485, 0.456, 0.406],
        std=[0.229, 0.224, 0.225]
    )
])

val_test_transforms = transforms.Compose([
    transforms.Resize((IMG_SIZE, IMG_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(
        mean=[0.485, 0.456, 0.406],
        std=[0.229, 0.224, 0.225]
    )
])

# =========================================================
# 4. Datasets & Loaders
# =========================================================
# Dataset 1
DATA_DIR1 = "/kaggle/input/oral-cancer3/Oral_Cancer3"
# Dataset 2
DATA_DIR2 = "/kaggle/input/tongue-cancer/dataset"
# Dataset 3
DATA_DIR3 = "/kaggle/input/kaggle"


train_dataset1 = datasets.ImageFolder(
    os.path.join(DATA_DIR1, "train"),
    transform=train_transforms
)

train_dataset2 = datasets.ImageFolder(
    os.path.join(DATA_DIR2, "train"),
    transform=train_transforms
)

# 🔒 SAFETY CHECKS (IMPORTANT)
print("Dataset 1 classes:", train_dataset1.classes)
print("Dataset 2 classes:", train_dataset2.classes)

print("Dataset 1 mapping:", train_dataset1.class_to_idx)
print("Dataset 2 mapping:", train_dataset2.class_to_idx)

assert train_dataset1.class_to_idx == train_dataset2.class_to_idx, \
    "Class mismatch between datasets!"


# Combine
train_dataset = ConcatDataset([train_dataset1, train_dataset2])




val_dataset1 = datasets.ImageFolder(
    os.path.join(DATA_DIR2, "val"),
    transform=val_test_transforms
)

val_dataset2 = datasets.ImageFolder(
    os.path.join(DATA_DIR3, "kaggle"),
    transform=val_test_transforms
)

# SAFETY CHECKS 
print("Dataset 1 classes:", val_dataset1.classes)
print("Dataset 2 classes:", val_dataset2.classes)

print("Dataset 1 mapping:", val_dataset1.class_to_idx)
print("Dataset 2 mapping:", val_dataset2.class_to_idx)

assert val_dataset1.class_to_idx == val_dataset2.class_to_idx, \
    "Class mismatch between datasets!"


# Combine
val_dataset = ConcatDataset([val_dataset1, val_dataset2])



test_dataset = datasets.ImageFolder(
    os.path.join(DATA_DIR2, "test"),
    transform=val_test_transforms
)

train_loader = DataLoader(train_dataset, batch_size=BATCH_SIZE, shuffle=True, num_workers=2)
val_loader = DataLoader(val_dataset, batch_size=BATCH_SIZE, shuffle=False, num_workers=2)
test_loader = DataLoader(test_dataset, batch_size=BATCH_SIZE, shuffle=False, num_workers=2)


class_names = test_dataset.classes
print("Classes:", class_names)

# =========================================================
# 5. Handle Class Imbalance
# =========================================================
targets = [label for _, label in train_dataset]
class_counts = np.bincount(targets)
class_weights = 1. / class_counts
weights = torch.tensor(class_weights, dtype=torch.float).to(device)

criterion = nn.CrossEntropyLoss(weight=weights)

# =========================================================
# 6. Model: EfficientNet-B0
# =========================================================
model = models.efficientnet_b0(pretrained=True)

# Replace classifier
in_features = model.classifier[1].in_features
model.classifier[1] = nn.Linear(in_features, 2)

model = model.to(device)

# =========================================================
# 7. Optimizer & Scheduler
# =========================================================
optimizer = optim.AdamW(model.parameters(), lr=LR, weight_decay=1e-4)

scheduler = optim.lr_scheduler.ReduceLROnPlateau(
    optimizer,
    mode="min",
    factor=0.3,
    patience=3
)


# =========================================================
# 8. Training Loop
# =========================================================
best_val_loss = float("inf")

for epoch in range(NUM_EPOCHS):
    print(f"\nEpoch [{epoch+1}/{NUM_EPOCHS}]")

    # -------- TRAIN --------
    model.train()
    train_loss = 0

    for images, labels in tqdm(train_loader):
        images, labels = images.to(device), labels.to(device)

        optimizer.zero_grad()
        outputs = model(images)
        loss = criterion(outputs, labels)
        loss.backward()
        optimizer.step()

        train_loss += loss.item()

    train_loss /= len(train_loader)

    # -------- VALIDATE --------
    model.eval()
    val_loss = 0
    val_preds, val_labels = [], []

    with torch.no_grad():
        for images, labels in val_loader:
            images, labels = images.to(device), labels.to(device)
            outputs = model(images)
            loss = criterion(outputs, labels)
            val_loss += loss.item()

            probs = torch.softmax(outputs, dim=1)[:, 1]
            val_preds.extend(probs.cpu().numpy())
            val_labels.extend(labels.cpu().numpy())

    val_loss /= len(val_loader)
    val_auc = roc_auc_score(val_labels, val_preds)

    print(f"Train Loss: {train_loss:.4f}")
    print(f"Val Loss:   {val_loss:.4f}")
    print(f"Val ROC-AUC:{val_auc:.4f}")

    scheduler.step(val_loss)

    # -------- SAVE BEST --------
    if val_loss < best_val_loss:
        best_val_loss = val_loss
        torch.save(model.state_dict(), "efficientnet_b0_best.pth")
        print("Best model saved")

# =========================================================
# 9. Final Test Evaluation
# =========================================================
model.load_state_dict(torch.load("efficientnet_b0_best.pth"))
model.eval()

test_preds, test_labels = [], []

with torch.no_grad():
    for images, labels in test_loader:
        images = images.to(device)
        outputs = model(images)
        probs = torch.softmax(outputs, dim=1)[:, 1]

        test_preds.extend(probs.cpu().numpy())
        test_labels.extend(labels.numpy())

test_preds_binary = [1 if p >= 0.5 else 0 for p in test_preds]

print("\nClassification Report:")
print(classification_report(test_labels, test_preds_binary, target_names=class_names))

print("Confusion Matrix:")
print(confusion_matrix(test_labels, test_preds_binary))

print("Test ROC-AUC:", roc_auc_score(test_labels, test_preds))
