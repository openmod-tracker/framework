const dirTree = require('directory-tree');
const path = require('path');

const technical = dirTree(path.join(__dirname, '../tech'), {extensions:/\.md/});
const tech_children_pre = !(technical == null) ? technical.children.map(children =>path.parse(children.name).name !== 'README' ? "tech/" + path.parse(children.name).name : '') : []
const tech_children = tech_children_pre.filter(tech => tech !='')
module.exports = {
    title: 'REMix',
    description: 'Documentation of the REMix framework for energy system optimization models ',
    base: '/' + process.env.PAGES_URL + '/',
    dest: 'public',
    theme: 'antdocs',
    head: [
        ['link', { rel: 'stylesheet', href: 'https://cdnjs.cloudflare.com/ajax/libs/KaTeX/0.5.1/katex.min.css' }]
    ],
    themeConfig: {
        logo: '/miso.png',
        
        repo: 'https://gitlab.dlr.de/remix/framework',
        repoLabel: 'Contribute!',
    
        docsRepo: 'https://gitlab.dlr.de/remix/framework',
        docsDir: 'docs',
        docsBranch: process.env.PAGES_BRANCH,
        editLinks: true,
        editLinkText: 'Help us improve this page!',
        
        nav: [
            { text: 'About', link: '/about/introduction' },
            { text: 'Getting started', link: '/setup/requirements' },
            { text: 'Explanations', link: '/explanations/' },
            { text: 'Tutorials', link: '/tutorials/tutorials-overview' },
            { text: 'Guides', link: '/guides/' },
            { text: 'GitLab', link: 'https://gitlab.dlr.de/remix/framework' }
        ],
        
        sidebar: {
            '/': [
                {
                    title: 'About',
                    collapsable: true,
                    sidebarDepth: 1,
                    children: [
                        'about/introduction',
                        'about/general_concept',
                        'about/feature-overview'
                        ]
                },
                {
                    title: 'Getting started',
                    collapsable: true,
                    sidebarDepth: 1,
                    children: [
                        'setup/requirements',
                        'setup/install-remix',
                        'setup/remix-lab'
                    ]
                },
                {
                    title: 'Technical Documentation',
                    path: '/tech/',
                    collapsable: true,
                    sidebarDepth: 1,
                    children: tech_children
                },
                 {
                    title: 'Explanations',
                    path: '/explanations/',
                    collapsable: true,
                    sidebarDepth: 1,
                    children: [
                        {
                            title: 'Features',
                            path: '/explanations/features/',
                            collapsable: true,
                            sidebarDepth: 1,
                            children: [
                                'explanations/features/transportation',
                                'explanations/features/MIP',                               
                            ]
                        },
                        {
                            title: 'Glossary',
							path: '/explanations/glossary',
							collapsable: true
                        }
                    ]
                },
                
                {
                    title: 'Tutorials',
                    collapsable: true,
                    sidebarDepth: 1,
                    children: [
                        'tutorials/tutorials-overview',
                        'tutorials/tutorial-01',
                        'tutorials/tutorial-02',
                        'tutorials/tutorial-03',
                        'tutorials/tutorial-04',
                    ]
                },
                
                {
                    title: 'Guides',
                    collapsable: true,
                    sidebarDepth: 1,
                    children: [
                        'guides/development-merging',
                        'guides/run-on-linux'
                    ]
                }
            ]
        }
    },
    extendMarkdown: md => {
        md.set({ breaks: true })
        md.use(require('markdown-it-katex'))
    }
}
