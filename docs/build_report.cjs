/* Generate report.pdf with Node, Marked and Playwright. */
const fs = require('node:fs');
const path = require('node:path');
const { pathToFileURL } = require('node:url');
const { marked } = require('marked');
const { chromium } = require('playwright');

const directory = __dirname;
const markdown = name => marked.parse(fs.readFileSync(path.join(directory, name), 'utf8'));
const imageURL = (...parts) => pathToFileURL(path.join(directory, ...parts)).href;
const clean = name => name.replace(/^\d+-/, '').replace(/-/g, ' ').replace(/\.jpg$/, '');
const css = `
@page { size: A4; margin: 16mm 18mm 19mm; }
@page landscape { size: A4 landscape; margin: 13mm 16mm 16mm; }
body { font: 12pt/1.27 "Times New Roman",serif; color: #17151a; }
h1,h2,h3 { color: #482364; line-height: 1.18; break-after: avoid; }
h1 { font-size: 23pt; } h2 { font-size: 16pt; margin-bottom: .35em; } h3 { font-size: 13pt; }
p { margin: .55em 0; orphans: 3; widows: 3; }
li { margin: .28em 0; } p, td { overflow-wrap: anywhere; }
.cover { break-after: page; min-height: 180mm; border-top: 5px solid #482364; padding-top: 33mm; }
.cover .course { color: #482364; letter-spacing: .085em; text-transform: uppercase; }
.cover h1 { font-size: 38pt; margin: 13mm 0 2mm; }
.cover h2 { font-size: 19pt; margin-bottom: 11mm; }
.cover table { margin-top: 10mm; }
table { width:100%; border-collapse: collapse; font-size: 10.5pt; }
thead { display: table-header-group; }
tr { break-inside: avoid; }
th { color: #482364; background:#eee7f5; text-align:left; }
td,th { padding: 3.6pt 5pt; border-bottom: 1px solid #ddd1e8; vertical-align: top; }
.chapter { break-before: page; }
.conclusion { break-inside: avoid; }
.landscape { page: landscape; break-before: page; break-after: page; }
.landscape h2 { margin-top: 0; }
.figure { margin: 0; text-align: center; }
.figure img { display: block; margin: auto; max-width: 100%; max-height: 154mm; object-fit: contain; }
.figure figcaption { margin-top: 4mm; font-size: 11pt; }
.evidence { display: inline-block; font-size: 10pt; letter-spacing: .07em; color: #482364; text-transform: uppercase; }
.screenshot .figure img { max-height: 151mm; }
`;

function figure(filename, title, caption) {
    return `<section class="landscape"><h2>${title}</h2><figure class="figure"><img src="${imageURL('erd',filename)}" alt="${title}"><figcaption>${caption}</figcaption></figure></section>`;
}

function evidence(group) {
    const screenshots = fs.readdirSync(path.join(directory,'screenshots',group)).filter(name => name.endsWith('.jpg')).sort();
    return screenshots.map(name => `<section class="landscape screenshot"><span class="evidence">Appendix · ${group}</span><h2>${clean(name).replace(/^./, s => s.toUpperCase())}</h2><figure class="figure"><img src="${imageURL('screenshots',group,name)}" alt="${clean(name)}"></figure></section>`).join('');
}

async function build() {
    const out = process.argv[2] || path.join(directory,'..','report.pdf');
    const source = process.argv[3] || path.join(directory,'report-source.html');
    const cover = `
      <section class="cover"><p class="course">Alexandria National University · Faculty of Engineering</p>
      <h1>BoardGame Haven</h1><h2>E-Commerce Order Processing System · playroom.</h2>
      <p>Introduction to Database Systems · Fall 2026</p><p>Group ID [GROUP ID]</p>
      <table><thead><tr><th>Student</th><th>Student ID</th><th>Assigned responsibility</th></tr></thead><tbody>
      <tr><td>[Member 1]</td><td>[Student ID]</td><td>[Contribution]</td></tr>
      <tr><td>[Member 2]</td><td>[Student ID]</td><td>[Contribution]</td></tr>
      <tr><td>[Member 3]</td><td>[Student ID]</td><td>[Contribution]</td></tr>
      <tr><td>[Member 4]</td><td>[Student ID]</td><td>[Contribution]</td></tr>
      </tbody></table>
      <p>Review copy · 15 December 2026</p><p>AI-assisted project materials. The requester reported separate instructor authorization. The group should verify names and contributions before submission.</p></section>`;
    const intro = `<section><h1>Project overview</h1><p>BoardGame Haven runs the playroom. storefront, a single-inventory online store selling board games, card games and puzzles in Egyptian pounds. Admins manage products, purchasing and promotions. Customers browse, keep a cart, complete a simulated payment and review order history.</p>
      <h2>System architecture</h2><p>The browser submits HTML forms to Flask. Jinja renders current data and validation messages. PyMySQL sends parameterized queries to MySQL 8.0.46. InnoDB enforces constraints, serializes conflicting writes with row locks and commits each transaction as a unit. Sessions link requests to accounts.</p>
      <h2>Report structure</h2><p>The design section connects the business requirements to implementation, then describes the conceptual model, schema and dependencies. The diagrams use Chen notation and mark participation. The testing section records the executed checks. Appendix images show the customer, admin and database screens.</p></section>`;
    const diagrams = [figure('conceptual_erd.svg', 'Conceptual model', 'Chen overview. Double lines indicate total participation. Each M:N relationship maps to an associative relation.'),
        ...[1,2,3].map(n => figure(`conceptual_attributes_${n}.svg`, `Conceptual attribute plate ${n}`, 'Underlined attributes are keys. Dashed ovals identify derived values.')),
        figure('relational_schema_diagram.svg','Relational schema','PK, FK and UQ identify primary, foreign and unique keys. Multiple PK columns in one relation form a composite key.')].join('');
    const close = `<section class="conclusion"><h2>Conclusion</h2><p>The database connects inventory, customer sales and supplier orders. The test run exercised checkout rollback, competing purchases, repeat delivery confirmation and exclusion of unsettled orders from sales figures. Order lines preserve the values recorded at purchase.</p></section>`;
    const html = `<!doctype html><html lang="en"><meta charset="utf-8"><title>BoardGame Haven · Project Report</title><style>${css}</style><body>${cover}${intro}${markdown('design.md')}${diagrams}
      <div class="chapter">${markdown('test_results.md')}${close}${markdown('references.md')}</div>
      ${evidence('customer')}${evidence('admin')}${evidence('database')}</body></html>`;
    fs.writeFileSync(source, html);
    const browser = await chromium.launch({executablePath: process.env.BGH_CHROME, headless: true});
    try {
        const page = await browser.newPage();
        await page.goto(pathToFileURL(source).href, {waitUntil: 'networkidle'});
        const broken = await page.locator('img').evaluateAll(images => images.filter(i => !i.complete || !i.naturalWidth).map(i => i.src));
        if (broken.length) throw Error('Missing report images: ' + broken.join(', '));
        await page.pdf({path: out, printBackground: true, preferCSSPageSize: true, displayHeaderFooter: true,
            headerTemplate: '<span></span>',
            footerTemplate: '<div style="width:100%;padding:0 16mm;font:9px Georgia;color:#55386b;display:flex;justify-content:space-between"><span>BoardGame Haven · Alexandria National University</span><span><span class="pageNumber"></span> / <span class="totalPages"></span></span></div>'});
        console.log((await page.locator('img').count()) + ' images verified in ' + out);
    } finally {
        await browser.close();
    }
}
build().catch(error => { console.error(error); process.exitCode = 1; });
