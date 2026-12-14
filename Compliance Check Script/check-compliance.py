import os

from azure.mgmt.security import SecurityCenter
from azure.identity import DefaultAzureCredential

SUBSCRIPTION_ID = os.environ["AZURE_SUBSCRIPTION_ID"]

credential = DefaultAzureCredential()
client = SecurityCenter(credential, SUBSCRIPTION_ID)

def main():
    # Defender for Cloud's overall secure score is named "ascScore"
    score = client.secure_scores.get("ascScore").current_score
    print(f"📊 Security Score: {score}/100")
    
    if score < 80:
        print("🔴 Alert: Below security standard!")
    else:
        print("🟢 All clear!")

if __name__ == "__main__":
    main()