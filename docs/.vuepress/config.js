const dirTree = require('directory-tree');
const path = require('path');

const technical = dirTree(path.join(__dirname, '../tech'), {extensions:/\.md/});
const tech_children = !(technical == null) ? technical.children.map(children =>path.parse(children.name).name !== 'README' ? "tech/" + path.parse(children.name).name : '') : []

module.exports = {
    title: 'REMix-MISO',
    description: 'Documentation of the MISO energy system model running on GitLab Pages',
    base: '/' + process.env.PAGES_URL + '/',
    dest: 'public',
    theme: 'antdocs',
    head: [
        ['link', { rel: 'stylesheet', href: 'https://cdnjs.cloudflare.com/ajax/libs/KaTeX/0.5.1/katex.min.css' }]
    ],
    themeConfig: {
        logo: '/miso.png',
        
        repo: 'https://gitlab.dlr.de/miso/miso-plain',
        repoLabel: 'Contribute!',
    
        docsRepo: 'https://gitlab.dlr.de/miso/miso-plain',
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
            { text: 'GitLab', link: 'https://gitlab.dlr.de/miso/miso-plain' }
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
                        'setup/install-miso',
                        'setup/miso-lab'
                    ]
                },
                {
                    title: 'Technical information',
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
                            title: 'Technologies',
                            path: '/explanations/technologies/',
                            collapsable: true,
                            sidebarDepth: 1,
                            children: [
                                'explanations/technologies/csp',
                                'explanations/technologies/conv_power_plants',
                                'explanations/technologies/dc_grid',
                                'explanations/technologies/electric_boiler',
                                'explanations/technologies/electric_heat_pump',
                                'explanations/technologies/electric_vehicles',
                                'explanations/technologies/electric_demand',
                                'explanations/technologies/fuel_boiler',
                                'explanations/technologies/storage',
                                'explanations/technologies/power_transmission',
                                'explanations/technologies/gas_transmission',
                                'explanations/technologies/variable_renewable_energy'
                            ]
                        },
			{
                            title: 'Methods',
                            path: '/explanations/methods/',
                            collapsable: true,
                            sidebarDepth: 1,
                            children: [
                                'explanations/methods/basic_method_aggregation',
                                'explanations/methods/basic_method_data-inheritance',
                                'explanations/methods/basic_method_indicators',
                                'explanations/methods/advanced_method_MIP',
                                'explanations/methods/advanced_method_resilience'
                            ]
                        },
                        {
                            title: 'Modules',
                            path: '/explanations/modules/',
                            collapsable: true,
                            sidebarDepth: 1,
                            children: [
                                'explanations/modules/framework_miso',
                                'explanations/modules/framework_sets',
                                'explanations/modules/core_converter',
                                'explanations/modules/core_transport'
                            ]
                        },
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
                        'tutorials/tutorial-05',
                        'tutorials/tutorial-06',
                        'tutorials/tutorial-07',
                        'tutorials/tutorial-08'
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
