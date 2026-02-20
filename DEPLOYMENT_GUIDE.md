# DEPLOYMENT GUIDE - GitHub + Namecheap

## ✅ Build Status: SUCCESS
Production build created at: `build/web/`

---

## 📋 STEP 1: Push to GitHub

### 1.1 Create GitHub Repository
1. Go to https://github.com/new
2. Repository name: `postads`
3. Description: `Flutter classified ads app with social login and smart matching`
4. Make it Public
5. Click "Create repository"

### 1.2 Link Local Repository to GitHub
Run these commands in your terminal (in the postads_app directory):

```bash
# Add remote repository (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/postads.git

# Push code to GitHub
git push -u origin master
```

### 1.3 Verify on GitHub
- Go to https://github.com/YOUR_USERNAME/postads
- You should see all your code uploaded

---

## 📋 STEP 2: Deploy to Namecheap

### 2.1 Build Production Files
Already done! Files are in `build/web/` directory.

### 2.2 Upload to Namecheap Hosting

#### Option A: File Manager (Easiest)
1. Log into Namecheap cPanel
2. Go to "File Manager"
3. Navigate to `public_html/` directory
4. Upload all files from `build/web/` folder
5. Make sure `index.html` is in the root

#### Option B: FTP
1. Use FTP client (FileZilla, WinSCP)
2. Connect to your Namecheap hosting:
   - Host: yourdomain.com or server IP
   - Username: your cPanel username
   - Password: your cPanel password
   - Port: 21 (or 22 for SFTP)
3. Upload `build/web/` contents to `public_html/`

### 2.3 Configure Domain
1. In Namecheap cPanel, go to "Domains"
2. Point your domain to the hosting
3. Wait for DNS propagation (5-30 minutes)

### 2.4 Test Your Live Site
- Visit: `https://yourdomain.com`
- The PostAds app should be live!

---

## 📋 STEP 3: Optional - Enable GitHub Pages (Free Alternative)

If you want free hosting without Namecheap:

### 3.1 Enable GitHub Pages
1. Go to your GitHub repository
2. Settings → Pages
3. Source: Deploy from a branch
4. Branch: master, Folder: / (root)
5. Click Save

### 3.2 Wait for Deployment
- GitHub will build and deploy automatically
- URL: `https://YOUR_USERNAME.github.io/postads`
- Wait 2-5 minutes for deployment

---

## 📁 Files to Upload (from build/web/)

```
build/web/
├── index.html          ← Main entry point
├── manifest.json       ← App manifest
├── favicon.png        ← Favicon
├── icons/             ← App icons
│   ├── Icon-192.png
│   ├── Icon-512.png
│   └── ...
└── assets/            ← Assets
    ├── fonts/
    └── ...
```

---

## 🔧 Troubleshooting

### Issue: App shows blank page
**Solution:** Make sure all files from `build/web/` are uploaded, not just `index.html`

### Issue: 404 errors
**Solution:** 
- Check if `index.html` is in the root directory
- Verify file permissions are readable (644)

### Issue: Styles not loading
**Solution:** 
- Clear browser cache
- Check if `manifest.json` is uploaded

### Issue: Images not showing
**Solution:** 
- Ensure `assets/` folder is uploaded
- Check browser console for errors

---

## 🌐 Your Live App URLs

After deployment, your app will be at:
- **Namecheap**: `https://yourdomain.com`
- **GitHub Pages** (if enabled): `https://YOUR_USERNAME.github.io/postads`

---

## 📝 Quick Checklist

- [ ] GitHub repository created
- [ ] Code pushed to GitHub
- [ ] Namecheap hosting purchased
- [ ] Domain configured
- [ ] Files uploaded to public_html
- [ ] Tested live website
- [ ] All features working (login, search, ads)

---

## 💡 Pro Tips

1. **Use GitHub Actions**: Automate deployment on every push
2. **Custom Domain**: Point your Namecheap domain to GitHub Pages
3. **SSL**: Enable HTTPS in Namecheap cPanel (free Let's Encrypt)
4. **CDN**: Use Cloudflare for faster global loading

---

## 📞 Need Help?

- Namecheap Support: https://www.namecheap.com/support/
- GitHub Docs: https://docs.github.com/en/pages
- Flutter Web: https://docs.flutter.dev/platform-integration/web

---

## 🎉 Success!

Your PostAds Flutter app is now:
- ✅ On GitHub
- ✅ Live on Namecheap
- ✅ Accessible worldwide
- ✅ Working with all features!
