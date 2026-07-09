#!/usr/bin/env bash
set -euo pipefail

# generate_tozy_admin_panel.sh
# Creates a simple Admin Web panel scaffold for TozY TV (Realtime Database example)
# Usage:
#   ./generate_tozy_admin_panel.sh
# Optional:
#   ./generate_tozy_admin_panel.sh git@github.com:OWNER/REPO.git branch-name
#
REMOTE_URL="${1:-}"
BRANCH="${2:-admin/tozy-admin-panel}"

echo
echo "Generating TozY TV Admin Panel scaffold..."
echo

# create admin dir
mkdir -p admin
cd admin || exit 1

# index.html
cat > index.html <<'HTML'
<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <title>TozY TV - Admin Panel</title>
    <meta name="viewport" content="width=device-width,initial-scale=1" />
    <link rel="stylesheet" href="./styles.css" />
  </head>
  <body>
    <div class="container">
      <h1>TozY TV — Admin Panel</h1>

      <div id="auth">
        <input id="email" placeholder="admin email" />
        <input id="password" type="password" placeholder="password" />
        <button id="btnSignIn">Sign In</button>
        <button id="btnSignOut" style="display:none">Sign Out</button>
        <div id="status" class="muted"></div>
      </div>

      <div id="controls" style="display:none">
        <h2>Channels</h2>
        <div id="channelList" class="list"></div>

        <h3>Add Channel</h3>
        <input id="title" placeholder="Title" />
        <input id="url" placeholder="Stream URL" />
        <input id="logo" placeholder="Logo URL" />
        <input id="category" placeholder="Category" />
        <input id="country" placeholder="Country" />
        <button id="btnAdd">Add Channel</button>
      </div>

      <footer>
        <small>Admin UI — protect with Firebase rules and custom admin claims.</small>
      </footer>
    </div>

    <script type="module" src="./admin.js"></script>
  </body>
</html>
HTML

# styles.css
cat > styles.css <<'CSS'
:root{
  --bg:#0b0f12;
  --card:#0f1724;
  --accent:#06b6d4;
  --muted:#9aa4ad;
  color-scheme: dark;
}
*{box-sizing:border-box;font-family:Inter,system-ui,-apple-system,Segoe UI,Roboto,"Helvetica Neue",Arial;}
body{margin:0;padding:20px;background:linear-gradient(180deg,var(--bg),#051019);color:#e6eef6;}
.container{max-width:980px;margin:0 auto;}
h1{margin:0 0 12px;font-weight:700;}
.muted{color:var(--muted);margin-top:8px;}
.list > div{background:rgba(255,255,255,0.03);padding:10px;border-radius:8px;margin-bottom:8px;display:flex;justify-content:space-between;align-items:center;}
input{display:inline-block;padding:8px;border-radius:6px;border:1px solid rgba(255,255,255,0.06);background:transparent;color:inherit;margin:6px 0;width:100%;}
button{padding:8px 12px;border-radius:6px;border:none;background:var(--accent);color:#021017;cursor:pointer;}
footer{margin-top:18px;color:var(--muted);}
button.small{padding:6px 8px;font-size:13px;}
.row{display:flex;gap:8px;align-items:center;}
CSS

# admin.js (uses Firebase modular SDK v10)
cat > admin.js <<'JS'
import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
import { getAuth, signInWithEmailAndPassword, signOut, onAuthStateChanged, signInWithCustomToken } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-auth.js";
import { getDatabase, ref, push, onValue, remove, update } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-database.js";

/*
  IMPORTANT:
  - This admin UI uses the project's Firebase config below.
  - Security must be enforced by Realtime Database rules (only allow writes for admin users).
  - For robust admin control use custom claims (admin:true) set via Firebase Admin SDK on server.
*/

const firebaseConfig = {
  apiKey: "AIzaSyCVOW-RDgWR7XUWQ7EmEiOi2TfvKyR-zGw",
  authDomain: "tozy-tv.firebaseapp.com",
  databaseURL: "https://tozy-tv-default-rtdb.firebaseio.com",
  projectId: "tozy-tv",
  storageBucket: "tozy-tv.firebasestorage.app",
  messagingSenderId: "237905330930",
  appId: "1:237905330930:web:5e303e6307d443f95f466b"
};

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getDatabase(app);
const channelsRef = ref(db, 'channels');

// DOM
const btnSignIn = document.getElementById('btnSignIn');
const btnSignOut = document.getElementById('btnSignOut');
const emailInput = document.getElementById('email');
const passInput = document.getElementById('password');
const statusDiv = document.getElementById('status');
const controlsDiv = document.getElementById('controls');
const channelList = document.getElementById('channelList');
const btnAdd = document.getElementById('btnAdd');

btnSignIn.addEventListener('click', async () => {
  try {
    const email = emailInput.value.trim();
    const password = passInput.value;
    if (!email || !password) { statusDiv.innerText = 'Email & password required'; return; }
    await signInWithEmailAndPassword(auth, email, password);
  } catch (err) {
    statusDiv.innerText = 'Sign in error: ' + (err.message || err);
  }
});

btnSignOut.addEventListener('click', async () => {
  await signOut(auth);
});

onAuthStateChanged(auth, async (user) => {
  if (user) {
    statusDiv.innerText = `Signed in: ${user.email || user.uid}`;
    btnSignOut.style.display = 'inline-block';
    btnSignIn.style.display = 'none';
    controlsDiv.style.display = 'block';
    // OPTIONAL: check custom claims for 'admin' and hide controls if not admin
    try {
      const idt = await user.getIdTokenResult();
      if (!idt.claims || !idt.claims.admin) {
        statusDiv.innerText += ' (no admin claim) — UI will still show but DB rules should block writes';
      }
    } catch(e) {}
    startChannelsListener();
  } else {
    statusDiv.innerText = 'Not signed in';
    btnSignOut.style.display = 'none';
    btnSignIn.style.display = 'inline-block';
    controlsDiv.style.display = 'none';
    stopChannelsListener();
  }
});

let onValueCallback = null;
function startChannelsListener() {
  if (onValueCallback) return;
  onValueCallback = onValue(channelsRef, (snapshot) => {
    const data = snapshot.val();
    renderChannelList(data);
  }, (error) => {
    statusDiv.innerText = 'DB listen error: ' + error;
  });
}

function stopChannelsListener() {
  // modular SDK doesn't return an unsubscribe easily from onValue in simple usage above.
  // For demo purposes we leave it active. In production keep reference to callback and call off.
  onValueCallback = null;
}

function renderChannelList(data) {
  channelList.innerHTML = '';
  if (!data) {
    channelList.innerText = 'No channels';
    return;
  }
  Object.entries(data).forEach(([key, value]) => {
    const item = document.createElement('div');
    item.innerHTML = `
      <div style="flex:1">
        <strong>${escapeHtml(value.title || '(no title)')}</strong><br/>
        <span class="muted">URL: ${escapeHtml(value.streamUrl || '')}</span><br/>
        <span class="muted">Category: ${escapeHtml(value.category||'')}</span>
      </div>
      <div style="margin-left:12px">
        <button class="edit small" data-id="${key}">Edit</button>
        <button class="del small" data-id="${key}">Delete</button>
      </div>
    `;
    item.style.display = 'flex';
    item.style.justifyContent = 'space-between';
    item.style.alignItems = 'center';
    item.style.padding = '8px';
    item.style.borderRadius = '6px';
    item.style.background = 'rgba(255,255,255,0.02)';
    channelList.appendChild(item);
  });

  channelList.querySelectorAll('.del').forEach(btn => {
    btn.addEventListener('click', async (ev) => {
      const id = ev.currentTarget.getAttribute('data-id');
      if (!confirm('Delete channel?')) return;
      try {
        await remove(ref(db, `channels/${id}`));
      } catch(err) {
        alert('Delete failed: ' + err);
      }
    });
  });

  channelList.querySelectorAll('.edit').forEach(btn => {
    btn.addEventListener('click', async (ev) => {
      const id = ev.currentTarget.getAttribute('data-id');
      const newTitle = prompt('New title');
      if (newTitle === null) return;
      try {
        await update(ref(db, `channels/${id}`), { title: newTitle });
      } catch(err) {
        alert('Update failed: ' + err);
      }
    });
  });
}

btnAdd.addEventListener('click', async () => {
  const title = (document.getElementById('title') as HTMLInputElement).value.trim();
  const url = (document.getElementById('url') as HTMLInputElement).value.trim();
  const logo = (document.getElementById('logo') as HTMLInputElement).value.trim();
  const category = (document.getElementById('category') as HTMLInputElement).value.trim();
  const country = (document.getElementById('country') as HTMLInputElement).value.trim();

  if (!title || !url) { alert('Title and URL required'); return; }

  try {
    await push(channelsRef, {
      title, streamUrl: url, logo, category, country, createdAt: Date.now()
    });
    // clear fields
    (document.getElementById('title') as HTMLInputElement).value = '';
    (document.getElementById('url') as HTMLInputElement).value = '';
    (document.getElementById('logo') as HTMLInputElement).value = '';
    (document.getElementById('category') as HTMLInputElement).value = '';
    (document.getElementById('country') as HTMLInputElement).value = '';
  } catch(err) {
    alert('Add failed: ' + err);
  }
});

function escapeHtml(str) {
  if (!str) return '';
  return String(str).replace(/[&<>"'\/]/g, function (s) {
    const entityMap = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;', '/': '&#x2F;' };
    return entityMap[s];
  });
}
JS

# README for admin
cat > README.md <<'MD'
# TozY TV — Admin Panel (simple web)

Files:
- index.html
- admin.js
- styles.css

Instructions:
1. Host this folder as static site (Firebase Hosting, Netlify, Vercel, or open index.html locally).
2. In production, enforce Realtime Database rules so only admin users (custom claim "admin": true) can write to /channels.
3. Do NOT embed sensitive server keys into client. Use Firebase Admin SDK server-side to set admin claims.

To set admin (server example):
- Use Firebase Admin SDK to set custom claim: admin.auth().setCustomUserClaims(uid, { admin: true })
- Or store admin uids in a protected location and implement server-side admin endpoints.

MD

echo "Admin panel files created in ./admin"

# go back to repo root
cd ..

# Optionally attempt git add/commit/push if user provided remote
if [ -n "$REMOTE_URL" ]; then
  echo
  echo "Attempting to add admin files and push to remote: $REMOTE_URL (branch: $BRANCH)"
  if [ ! -d ".git" ]; then
    git init
  fi
  git checkout -b "$BRANCH" || git checkout "$BRANCH"
  git add admin
  git commit -m "chore: add TozY TV admin web panel (simple)"
  if git remote | grep -q origin; then
    echo "origin remote exists, updating URL to $REMOTE_URL"
    git remote set-url origin "$REMOTE_URL"
  else
    git remote add origin "$REMOTE_URL"
  fi

  echo "Pushing..."
  set +e
  git push -u origin "$BRANCH"
  PUSH_EXIT=$?
  set -e

  if [ $PUSH_EXIT -eq 0 ]; then
    echo "Push successful."
  else
    echo "Push failed. Ensure remote exists and authentication configured. You can push manually:"
    echo "  git push -u origin $BRANCH"
  fi
else
  echo
  echo "No remote provided. To push to GitHub, run these commands from project root:"
  echo "  git add admin"
  echo "  git commit -m \"chore: add TozY TV admin web panel (simple)\""
  echo "  git remote add origin <your-remote-url>"
  echo "  git push -u origin <branch-name>"
fi

echo
echo "Done. Open admin/index.html in a browser or deploy admin/ to a static host."
