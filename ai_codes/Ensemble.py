# ====================================================
# 1. Setup
# ====================================================
import os
import torch
import torch.nn as nn
import torch.nn.functional as F
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader
from sklearn.metrics import classification_report, confusion_matrix, roc_auc_score

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
print("Using device:", device)

# ====================================================
# 2. Data Preparation
# ====================================================
test_transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406],
                         [0.229, 0.224, 0.225])
])


DATA_DIR = "/kaggle/input/tongue-cancer/dataset"
test_dataset = datasets.ImageFolder(
    os.path.join(DATA_DIR, "test"),
    transform=test_transform
)
test_loader = DataLoader(test_dataset, batch_size=32, shuffle=False, num_workers=2)

print("Test Classes:", test_dataset.classes)


# ====================================================
# 3. Load Pretrained Models
# ====================================================

MODEL_DIR = "/kaggle/input/my-models/"
for f in ["efficientnet_b0_best.pth", "mobilenet_v2_best.pth", "resnet34_best.pth"]:
    path = MODEL_DIR + f
    print(f"{f}: exists={os.path.exists(path)}, size={os.path.getsize(path)/1024/1024:.2f} MB")


# EfficientNet-B0
efficientnet = models.efficientnet_b0(weights=None)
efficientnet.classifier[1] = nn.Linear(
    efficientnet.classifier[1].in_features, 2
)

efficientnet.load_state_dict(
    torch.load(MODEL_DIR + "efficientnet_b0_best.pth", map_location=device)
)
efficientnet.to(device)
efficientnet.eval()



mobilenet = models.mobilenet_v2(weights=None)
mobilenet.classifier[1] = nn.Linear(
    mobilenet.classifier[1].in_features, 2
)

mobilenet.load_state_dict(
    torch.load(MODEL_DIR + "mobilenet_v2_best.pth", map_location=device)
)
mobilenet.to(device)
mobilenet.eval()


resnet = models.resnet34(weights=None)
resnet.fc = nn.Linear(resnet.fc.in_features, 2)

resnet.load_state_dict(
    torch.load(MODEL_DIR + "resnet34_best.pth", map_location=device)
)
resnet.to(device)
resnet.eval()


models_list = [efficientnet, mobilenet, resnet]
weights = [0.4, 0.35, 0.25]
print("Loaded 3 models for ensemble.")



# ====================================================
# 4. Ensemble Evaluation
# ====================================================
y_true, y_pred, y_prob = [], [], []

with torch.no_grad():
    for inputs, labels in test_loader:
        inputs, labels = inputs.to(device), labels.to(device)

        # collect predictions from each model
        outputs = []
        for m in models_list:
            probs = F.softmax(m(inputs), dim=1)
            outputs.append(probs)

        # average probs (soft voting)
        weighted_outputs = torch.stack([w * o for w, o in zip(weights, outputs)])
        avg_probs = torch.sum(weighted_outputs, dim=0)


        preds = torch.argmax(avg_probs, dim=1)

        y_true.extend(labels.cpu().numpy())
        y_pred.extend(preds.cpu().numpy())
        y_prob.extend(avg_probs[:, 1].cpu().numpy())



# ====================================================
# 5. Metrics
# ====================================================
print("Classification Report:\n", classification_report(y_true, y_pred, target_names=test_dataset.classes))
print("Confusion Matrix:\n", confusion_matrix(y_true, y_pred))
print("ROC AUC:", roc_auc_score(y_true, y_prob))
