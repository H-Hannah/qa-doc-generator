import os
import sys
import json
import urllib.request

def load_env():
    env_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), '.env')
    if os.path.exists(env_path):
        with open(env_path, 'r') as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith('#'):
                    if '=' in line:
                        key, value = line.split('=', 1)
                        os.environ[key.strip()] = value.strip()

def fetch_figma_node(file_key, node_id):
    load_env()
    token = os.getenv("FIGMA_ACCESS_TOKEN")
    
    if not token:
        print("Error: FIGMA_ACCESS_TOKEN not found in .env file.")
        print("Please create a .env file in the project root and add: FIGMA_TOKEN=your_personal_access_token")
        sys.exit(1)
        
    # Replace '-' with ':' for node_id if necessary
    node_id = node_id.replace('-', ':')
    
    url = f"https://api.figma.com/v1/files/{file_key}/nodes?ids={node_id}"
    
    req = urllib.request.Request(url)
    req.add_header("X-Figma-Token", token)
    
    try:
        with urllib.request.urlopen(req) as response:
            data = json.loads(response.read().decode('utf-8'))
            return data
    except urllib.error.HTTPError as e:
        print(f"HTTP Error: {e.code} - {e.reason}")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

def extract_text(node):
    text_content = []
    if not isinstance(node, dict):
        return text_content
        
    if node.get("type") == "TEXT":
        text = node.get("characters", "")
        if text:
            text_content.append(text)
            
    if "children" in node:
        for child in node["children"]:
            text_content.extend(extract_text(child))
            
    return text_content

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python fetch_figma.py <file_key> <node_id>")
        sys.exit(1)
        
    file_key = sys.argv[1]
    node_id = sys.argv[2]
    
    data = fetch_figma_node(file_key, node_id)
    
    # Extract nodes
    nodes = data.get("nodes", {})
    if not nodes:
        print("No nodes found.")
        sys.exit(0)
        
    for nid, node_data in nodes.items():
        document = node_data.get("document", {})
        texts = extract_text(document)
        print(f"--- Text from Node {nid} ---")
        for t in texts:
            if t.strip():
                print(t.strip())
