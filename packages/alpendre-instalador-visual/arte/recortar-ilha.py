import sys
from rembg import remove, new_session
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB")
s = new_session(sys.argv[3])
m = remove(im, session=s, only_mask=True, post_process_mask=True)
m.save(sys.argv[2])
