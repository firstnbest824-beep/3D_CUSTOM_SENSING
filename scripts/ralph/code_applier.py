#!/usr/bin/env python3
import re
import os
import sys

def apply_code(content, project_root):
    """
    Parses content for <FILE path="...">...</FILE> blocks and writes them.
    Expects format:
    <FILE path="relative/path/to/file">
    CONTENT...
    </FILE>
    """
    # Pattern to find <FILE path="...">...</FILE> blocks (non-greedy)
    pattern = re.compile(r'<FILE\s+path=["\'](.*?)["\']>(.*?)</FILE>', re.DOTALL)
    matches = pattern.findall(content)
    
    if not matches:
        return False, "No <FILE> blocks found in the content."
    
    results = []
    for file_path, file_content in matches:
        # Clean up leading/trailing whitespace/newlines from content
        file_content = file_content.strip("\n")
        
        full_path = os.path.join(project_root, file_path)
        dir_name = os.path.dirname(full_path)
        
        try:
            if not os.path.exists(dir_name):
                os.makedirs(dir_name, exist_ok=True)
            
            with open(full_path, "w", encoding="utf-8") as f:
                f.write(file_content)
            results.append(f"Successfully wrote {file_path}")
        except Exception as e:
            results.append(f"Failed to write {file_path}: {str(e)}")
            return False, "\n".join(results)
            
    return True, "\n".join(results)

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: code_applier.py <output_file_from_llm> <project_root>")
        sys.exit(1)
        
    output_file = sys.argv[1]
    root_dir = sys.argv[2]
    
    if not os.path.exists(output_file):
        print(f"Error: {output_file} not found.")
        sys.exit(1)
        
    with open(output_file, "r", encoding="utf-8") as f:
        llm_output = f.read()
        
    success, message = apply_code(llm_output, root_dir)
    print(message)
    sys.exit(0 if success else 1)
