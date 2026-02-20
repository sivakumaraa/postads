# DEPLOYMENT GUIDE - perspectivetechnology.in/PostAds

## ✅ Build Status: SUCCESS
Production build created at: `build/web/`  
Base HREF configured for: `/PostAds/`

---

## 🌐 Your Live URL
**https://www.perspectivetechnology.in/PostAds**

---

## 📋 STEP 1: Upload to Namecheap (File Manager)

### 1.1 Log into Namecheap cPanel
1. Go to: https://namecheap.com → My Account → Dashboard
2. Find your hosting package
3. Click "Go to cPanel"

### 1.2 Open File Manager
1. In cPanel, find "Files" section
2. Click "File Manager"
3. Navigate to: `public_html/`

### 1.3 Create PostAds Directory
1. In `public_html/`, click "+ Folder" (or "New Folder")
2. Name it: `PostAds`
3. Double-click to enter the `PostAds` folder

### 1.4 Upload Build Files
1. Click "Upload" button
2. Select ALL files from: `D:\PostAds\postads_app\build\web\`
3. Upload these files:
   - `index.html` ← MUST be in the folder
   - `manifest.json`
   - `favicon.png`
   - `icons/` (folder with all icon files)
   - `assets/` (folder with fonts and assets)
   - `flutter.js`
   - `flutter_bootstrap.js`
   - `version.json`
   - Any `.js` and `.wasm` files

### 1.5 Verify Upload
- Make sure `index.html` is directly inside `public_html/PostAds/`
- Folder structure should look like:
```
public_html/
└── PostAds/
    ├── index.html
    ├── manifest.json
    ├── flutter.js
    ├── flutter_bootstrap.js
    ├── favicon.png
    ├── icons/
    │   ├── Icon-192.png
    │   └── Icon-512.png
    └── assets/
        └── fonts/
```

---

## 📋 STEP 2: Test Your Live App

### 2.1 Visit Your URL
Open browser and go to:
```
https://www.perspectivetechnology.in/PostAds
```

### 2.2 Verify All Features
- [ ] Social login buttons appear
- [ ] Search icon works
- [ ] INR prices display correctly
- [ ] Ads load properly
- [ ] Navigation tabs work
- [ ] Create ad dialog opens
- [ ] Match screen accessible

---

## 📋 STEP 3: GitHub Repository (Optional but Recommended)

### 3.1 Create GitHub Repo
1. Visit: https://github.com/new
2. Repository name: `postads`
3. Description: `Flutter classified ads app - hosted at perspectivetechnology.in/PostAds`
4. Make it **Public**
5. Click **Create repository**

### 3.2 Push Your Code
Run in terminal (in `D:\PostAds\postads_app`):
```bash
git remote add origin https://github.com/sivakumaraa/postads.git
git push -u origin master
```

---

## 🔧 Important Notes

### Base HREF Configuration
The app is built with `--base-href /PostAds/` which means:
- All assets load from `/PostAds/...`
- Works perfectly for subdirectory deployment
- No 404 errors for resources

### If App Shows Blank Page
**Common Issue**: Missing files in upload
**Solution**: 
1. Re-upload ALL files from `build/web/`
2. Make sure `index.html` is present
3. Clear browser cache (Ctrl+Shift+R)

### If Styles Don't Load
**Solution**:
1. Check if `manifest.json` is uploaded
2. Verify `assets/` folder is complete
3. Check browser console for errors (F12 → Console)

---

## 📂 File Locations

### On Your Computer:
```
D:\PostAds\postads_app\build\web\
├── index.html          ← Main file
├── manifest.json       ← App config
├── flutter.js         ← Flutter engine
├── flutter_bootstrap.js
├── favicon.png
├── version.json
├── icons/             ← App icons
│   ├── Icon-192.png
│   ├── Icon-512.png
│   ├── Icon-maskable-192.png
│   └── Icon-maskable-512.png
└── assets/
    ├── fonts/
    │   ├── MaterialIcons-Regular.otf
    │   └── CupertinoIcons.ttf
    └── AssetManifest.bin
    └── AssetManifest.json
    └── FontManifest.json
```

### On Namecheap Server:
```
/home/username/public_html/PostAds/
├── index.html
├── manifest.json
├── flutter.js
├── flutter_bootstrap.js
├── favicon.png
├── version.json
├── icons/
└── assets/
```

---

## 🚀 Quick Deployment Checklist

- [ ] Logged into Namecheap cPanel
- [ ] Opened File Manager
- [ ] Created `PostAds` folder in `public_html/`
- [ ] Uploaded ALL files from `build/web/`
- [ ] Verified `index.html` is present
- [ ] Tested URL: https://www.perspectivetechnology.in/PostAds
- [ ] App loads without errors
- [ ] All features working
- [ ] (Optional) Pushed code to GitHub

---

## 📞 Support

**App Developer**: Sivakumar AA  
**Email**: sivakumaraa@gmail.com  
**Live URL**: https://www.perspectivetechnology.in/PostAds

---

## 🎉 Success!

After deployment, your PostAds app will be live at:
**https://www.perspectivetechnology.in/PostAds**

Users worldwide can now:
- ✅ Post classified ads
- ✅ Search for items
- ✅ Social login
- ✅ Get match notifications
- ✅ Use INR currency

---

## 💡 Pro Tips

1. **SSL**: Enable HTTPS in Namecheap (free Let's Encrypt)
2. **CDN**: Use Cloudflare for faster global loading
3. **Analytics**: Add Google Analytics to track visitors
4. **SEO**: Update meta tags in `web/index.html`
5. **Cache**: Files are cached; use Ctrl+F5 to hard refresh during testing
