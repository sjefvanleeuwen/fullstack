class WikiRenderer {
    constructor() {
        this.currentFile = null;
        this.markdownContent = document.getElementById('markdownContent');
        this.loading = document.getElementById('loading');
        this.currentPageSpan = document.getElementById('currentPage');
        this.isDarkMode = localStorage.getItem('darkMode') === 'true';
        
        this.initializeMarked();
        this.initializeEventListeners();
        this.initializeTheme();
        this.loadDefaultPage();
    }

    initializeMarked() {
        // Configure marked with syntax highlighting
        marked.setOptions({
            highlight: function(code, lang) {
                if (lang && hljs.getLanguage(lang)) {
                    try {
                        return hljs.highlight(code, { language: lang }).value;
                    } catch (err) {
                        console.error('Highlighting error:', err);
                    }
                }
                return hljs.highlightAuto(code).value;
            },
            breaks: true,
            gfm: true
        });

        // Custom renderer for images to handle relative paths
        const renderer = new marked.Renderer();
        renderer.image = function(href, title, text) {
            // Handle relative image paths
            if (href.startsWith('./')) {
                href = '../' + href.substring(2);
            }
            return `<img src="${href}" alt="${text}" title="${title || ''}" class="markdown-image">`;
        };

        // Custom renderer for links
        renderer.link = function(href, title, text) {
            if (href.endsWith('.md')) {
                return `<a href="#" class="internal-link" data-file="${href}" title="${title || ''}">${text}</a>`;
            }
            return `<a href="${href}" title="${title || ''}" target="_blank" rel="noopener noreferrer">${text}</a>`;
        };

        marked.use({ renderer });
    }

    initializeEventListeners() {
        // Navigation links
        document.addEventListener('click', (e) => {
            if (e.target.classList.contains('nav-link') || e.target.closest('.nav-link')) {
                e.preventDefault();
                const link = e.target.classList.contains('nav-link') ? e.target : e.target.closest('.nav-link');
                const fileName = link.getAttribute('data-file');
                this.loadMarkdownFile(fileName);
                this.setActiveNavItem(link);
            }

            // Internal markdown links
            if (e.target.classList.contains('internal-link')) {
                e.preventDefault();
                const fileName = e.target.getAttribute('data-file');
                this.loadMarkdownFile(fileName);
            }
        });

        // Theme toggle
        document.getElementById('toggleTheme').addEventListener('click', () => {
            this.toggleTheme();
        });

        // Sidebar toggle
        document.getElementById('sidebarToggle').addEventListener('click', () => {
            this.toggleSidebar();
        });

        // Export PDF (placeholder)
        document.getElementById('exportPdf').addEventListener('click', () => {
            this.exportToPdf();
        });
    }

    initializeTheme() {
        if (this.isDarkMode) {
            document.body.classList.add('dark-mode');
            document.getElementById('toggleTheme').innerHTML = '<i class="fas fa-sun"></i> Light Mode';
        }
    }

    async loadMarkdownFile(fileName) {
        try {
            this.showLoading();
            
            // Determine the file path
            let filePath;
            if (fileName === 'graphql-architecture.md') {
                filePath = '../graphql-architecture.md';
            } else {
                filePath = `docs/${fileName}`;
            }

            const response = await fetch(filePath);
            if (!response.ok) {
                throw new Error(`Failed to load ${fileName}: ${response.status}`);
            }

            const markdownText = await response.text();
            const htmlContent = marked.parse(markdownText);
            
            this.markdownContent.innerHTML = htmlContent;
            this.currentFile = fileName;
            this.updatePageTitle(fileName);
            this.hideLoading();
            
            // Re-highlight code blocks
            this.markdownContent.querySelectorAll('pre code').forEach((block) => {
                hljs.highlightElement(block);
            });

            // Initialize Mermaid diagrams if any
            if (this.markdownContent.querySelector('.language-mermaid')) {
                mermaid.init();
            }

            // Scroll to top
            this.markdownContent.scrollTop = 0;

        } catch (error) {
            console.error('Error loading markdown file:', error);
            this.showError(error.message);
        }
    }

    loadDefaultPage() {
        this.loadMarkdownFile('graphql-architecture.md');
    }

    setActiveNavItem(activeLink) {
        document.querySelectorAll('.nav-link').forEach(link => {
            link.classList.remove('active');
        });
        activeLink.classList.add('active');
    }

    updatePageTitle(fileName) {
        const pageNames = {
            'graphql-architecture.md': 'Architecture Overview',
            'getting-started.md': 'Getting Started',
            'api-reference.md': 'API Reference',
            'deployment.md': 'Deployment Guide',
            'examples.md': 'Examples'
        };
        
        const pageName = pageNames[fileName] || fileName.replace('.md', '');
        this.currentPageSpan.textContent = pageName;
        document.title = `${pageName} - GraphQL CMS Documentation`;
    }

    showLoading() {
        this.loading.style.display = 'block';
        this.markdownContent.style.display = 'none';
    }

    hideLoading() {
        this.loading.style.display = 'none';
        this.markdownContent.style.display = 'block';
    }

    showError(message) {
        this.hideLoading();
        this.markdownContent.innerHTML = `
            <div class="error-message">
                <i class="fas fa-exclamation-triangle"></i>
                <h3>Error Loading Documentation</h3>
                <p>${message}</p>
                <p>Please make sure the markdown file exists and is accessible.</p>
            </div>
        `;
    }

    toggleTheme() {
        this.isDarkMode = !this.isDarkMode;
        document.body.classList.toggle('dark-mode');
        localStorage.setItem('darkMode', this.isDarkMode);
        
        const themeButton = document.getElementById('toggleTheme');
        themeButton.innerHTML = this.isDarkMode 
            ? '<i class="fas fa-sun"></i> Light Mode'
            : '<i class="fas fa-moon"></i> Dark Mode';
    }

    toggleSidebar() {
        const sidebar = document.getElementById('sidebar');
        sidebar.classList.toggle('collapsed');
    }

    exportToPdf() {
        // Simple implementation using window.print()
        // For more advanced PDF export, you could integrate libraries like jsPDF or Puppeteer
        if (this.currentFile) {
            const printWindow = window.open('', '_blank');
            const htmlContent = this.markdownContent.innerHTML;
            
            printWindow.document.write(`
                <!DOCTYPE html>
                <html>
                <head>
                    <title>${this.currentPageSpan.textContent}</title>
                    <style>
                        body { font-family: Arial, sans-serif; margin: 20px; }
                        pre { background: #f5f5f5; padding: 10px; border-radius: 4px; overflow-x: auto; }
                        code { background: #f5f5f5; padding: 2px 4px; border-radius: 3px; }
                        img { max-width: 100%; height: auto; }
                        table { border-collapse: collapse; width: 100%; }
                        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
                        th { background-color: #f2f2f2; }
                    </style>
                </head>
                <body>
                    <h1>${this.currentPageSpan.textContent}</h1>
                    ${htmlContent}
                </body>
                </html>
            `);
            
            printWindow.document.close();
            printWindow.print();
        }
    }
}

// Initialize the wiki when the page loads
document.addEventListener('DOMContentLoaded', () => {
    new WikiRenderer();
});

// Handle hash-based navigation
window.addEventListener('hashchange', () => {
    const hash = window.location.hash.substring(1);
    if (hash) {
        const fileName = hash + '.md';
        const wikiRenderer = new WikiRenderer();
        wikiRenderer.loadMarkdownFile(fileName);
    }
});