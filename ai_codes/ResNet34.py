# ===============================
# Imports & Setup
# ===============================
import os
import torch
import torch.nn as nn
import torch.optim as optim
from torch.utils.data import DataLoader
from torch.optim.lr_scheduler import CosineAnnealingLR
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader
from torch.utils.data import ConcatDataset
import copy

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

# -----------------------
# 1. Data Augmentation
# -----------------------
train_transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.RandomHorizontalFlip(),
    transforms.RandomRotation(15),
    transforms.ColorJitter(brightness=0.1, contrast=0.1),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406],
                         [0.229, 0.224, 0.225])
])

val_test_transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406],
                         [0.229, 0.224, 0.225])
])

# =========================================================
# 2. Datasets & Loaders
# =========================================================
# Dataset 1
DATA_DIR1 = "/kaggle/input/oral-cancer3/Oral_Cancer3"
# Dataset 2
DATA_DIR2 = "/kaggle/input/tongue-cancer/dataset"
# Dataset 3
DATA_DIR3 = "/kaggle/input/kaggle"


train_dataset1 = datasets.ImageFolder(
    os.path.join(DATA_DIR1, "train"),
    transform=train_transform
)

train_dataset2 = datasets.ImageFolder(
    os.path.join(DATA_DIR2, "train"),
    transform=train_transform
)

# SAFETY CHECKS (IMPORTANT)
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
    transform=val_test_transform
)

val_dataset2 = datasets.ImageFolder(
    os.path.join(DATA_DIR3, "kaggle"),
    transform=val_test_transform
)

# SAFETY CHECKS (IMPORTANT)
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
    transform=val_test_transform
)

BATCH_SIZE = 32

train_loader = DataLoader(train_dataset, batch_size=BATCH_SIZE, shuffle=True, num_workers=2)
val_loader = DataLoader(val_dataset, batch_size=BATCH_SIZE, shuffle=False, num_workers=2)
test_loader = DataLoader(test_dataset, batch_size=BATCH_SIZE, shuffle=False, num_workers=2)


class_names = test_dataset.classes
print("Classes:", class_names)

# -----------------------
# 3. Model Setup
# -----------------------
model = models.resnet34(pretrained=True)
model.fc = nn.Linear(model.fc.in_features, 2)
model = model.to(device)

# Unfreeze backbone for fine-tuning
for param in model.parameters():
    param.requires_grad = True

# -----------------------
# 4. Loss Functions
# -----------------------
import numpy as np

class FocalLoss(nn.Module):
    def __init__(self, alpha=None, gamma=2, reduction='mean'):
        super(FocalLoss, self).__init__()
        if isinstance(alpha, (list, np.ndarray, torch.Tensor)):
            self.alpha = torch.tensor(alpha, dtype=torch.float32)
        else:
            self.alpha = alpha
        self.gamma = gamma
        self.reduction = reduction
        self.ce = nn.CrossEntropyLoss(reduction='none')

    def forward(self, inputs, targets):
        ce_loss = self.ce(inputs, targets) 
        pt = torch.exp(-ce_loss)            

        if isinstance(self.alpha, torch.Tensor):
            if self.alpha.device != inputs.device:
                self.alpha = self.alpha.to(inputs.device)
            at = self.alpha[targets]        
        else:
            at = self.alpha 

        focal_loss = at * (1 - pt) ** self.gamma * ce_loss

        if self.reduction == 'mean':
            return focal_loss.mean()
        elif self.reduction == 'sum':
            return focal_loss.sum()
        else:
            return focal_loss

benign_count = 405
malignant_count = 264
total = benign_count + malignant_count

alpha_benign = total / (2 * benign_count)
alpha_malignant = total / (2 * malignant_count)

criterion = FocalLoss(alpha=[alpha_benign, alpha_malignant], gamma=2)


# -----------------------
# 5. Optimizer & Scheduler
# -----------------------
optimizer = optim.Adam(model.parameters(), lr=1e-4, weight_decay=1e-4)
scheduler = CosineAnnealingLR(optimizer, T_max=10, eta_min=1e-6)


# -----------------------
# 6. Training Loop
# -----------------------

def train_model(model, criterion, optimizer, scheduler, num_epochs=20, patience=5):
    best_model_wts = copy.deepcopy(model.state_dict())
    best_acc = 0.0
    counter = 0

    for epoch in range(num_epochs):
        print(f"Epoch {epoch+1}/{num_epochs}")
        print("-" * 30)

        for phase in ['train', 'val']:
            if phase == 'train':
                model.train()
                dataloader = train_loader
            else:
                model.eval()
                dataloader = val_loader

            running_loss = 0.0
            running_corrects = 0

            for inputs, labels in dataloader:
                inputs, labels = inputs.to(device), labels.to(device)
                optimizer.zero_grad()

                with torch.set_grad_enabled(phase == 'train'):
                    outputs = model(inputs)
                    _, preds = torch.max(outputs, 1)
                    loss = criterion(outputs, labels)

                    if phase == 'train':
                        loss.backward()
                        optimizer.step()

                running_loss += loss.item() * inputs.size(0)
                running_corrects += torch.sum(preds == labels.data)

            epoch_loss = running_loss / len(dataloader.dataset)
            epoch_acc = running_corrects.double() / len(dataloader.dataset)

            print(f"{phase} Loss: {epoch_loss:.4f} Acc: {epoch_acc:.4f}")

            if phase == 'val':
                scheduler.step()
                if epoch_acc > best_acc:
                    best_acc = epoch_acc
                    best_model_wts = copy.deepcopy(model.state_dict())
                    counter = 0
                else:
                    counter += 1

        print()
        if counter >= patience:
            print("Early stopping triggered")
            break

    model.load_state_dict(best_model_wts)
    print(f"Best val Acc: {best_acc:.4f}")
    return model

# -----------------------
# 7. Run Training
# -----------------------
model = train_model(model, criterion, optimizer, scheduler, num_epochs=20, patience=5)

# -----------------------
# 8. Save Best Model
# -----------------------
torch.save(model.state_dict(), "resnet34_best.pth")
print("ResNet34 model saved as resnet34_best.pth")

# ====================================================
# 9. Evaluation on Test Set
# ====================================================
from sklearn.metrics import classification_report, confusion_matrix, roc_auc_score, ConfusionMatrixDisplay
import matplotlib.pyplot as plt

model.eval()
y_true, y_pred, y_prob = [], [], []
with torch.no_grad():
    for inputs, labels in test_loader:
        inputs, labels = inputs.to(device), labels.to(device)
        outputs = model(inputs)
        probs = torch.softmax(outputs, dim=1)[:,1]
        _, preds = outputs.max(1)

        y_true.extend(labels.cpu().numpy())
        y_pred.extend(preds.cpu().numpy())
        y_prob.extend(probs.cpu().numpy())

print(classification_report(y_true, y_pred, target_names=test_dataset.classes))

print("ROC AUC:", roc_auc_score(y_true, y_prob))

cm = confusion_matrix(y_true, y_pred)
disp = ConfusionMatrixDisplay(confusion_matrix=cm, display_labels=test_dataset.classes)
disp.plot(cmap='Blues')
plt.title("Confusion Matrix")
plt.show()
