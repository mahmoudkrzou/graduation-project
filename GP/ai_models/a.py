import torch
from torchvision import models
import torch.nn as nn

# --------------------------
# Paths
# --------------------------
pth_model_path = "tongue_mobilenetv2.pt"
onnx_model_path = "tongue_mobilenetv2.onnx"

# --------------------------
# Load MobileNetV2 architecture
# --------------------------
# Assume the final classifier was changed for your dataset
model = models.mobilenet_v2(pretrained=False)
# Example: if your MobileNetV2 has 2 classes in the classifier:
model.classifier[1] = nn.Linear(model.last_channel, 2)

# Load trained weights
model.load_state_dict(torch.load(pth_model_path, map_location='cpu'))
model.eval()  # Set to evaluation mode

# --------------------------
# Dummy input
# --------------------------
dummy_input = torch.randn(1, 3, 224, 224)  # batch size 1, 3x224x224 image

# --------------------------
# Export to ONNX
# --------------------------
torch.onnx.export(
    model,
    dummy_input,
    onnx_model_path,
    export_params=True,
    opset_version=11,       # ONNX version
    do_constant_folding=True,
    input_names=['input'],
    output_names=['output'],
    dynamic_axes={'input': {0: 'batch_size'}, 'output': {0: 'batch_size'}}  # allow variable batch size
)

print(f"✅ MobileNetV2 model successfully converted to ONNX and saved at {onnx_model_path}")
