const { chromium } = require('playwright');
const path = require('node:path');
const fs = require('node:fs');

const root = process.env.BGH_SCREENSHOTS || path.join(__dirname, '..', 'docs', 'screenshots');
const base = process.env.BGH_URL || 'http://127.0.0.1:5000';
const secret = 'HavenDemo!2026';

async function main() {
    const browser = await chromium.launch({executablePath: process.env.BGH_CHROME, headless: true});
    try {
        const desktop = {width: 1500, height: 960};
        const context = await browser.newContext({viewport: desktop, deviceScaleFactor: 1});
        const page = await context.newPage();
        const errors = [];
        page.on('pageerror', error => errors.push(error.message));
        page.on('response', response => {
            if (response.status() >= 400) errors.push(response.status() + ' ' + response.url());
        });

        async function capture(directory, name, route) {
            if (route) {
                const response = await page.goto(base + route);
                if (!response?.ok()) throw Error('Page failed: ' + route);
            }
            await page.locator('h1').first().waitFor();
            await page.evaluate(() => document.fonts.ready);
            const broken = await page.locator('img').evaluateAll(images => images.filter(image => !image.complete || image.naturalWidth === 0).length);
            if (broken) throw Error('Broken images at ' + page.url());
            const overflow = await page.evaluate(() => document.documentElement.scrollWidth > innerWidth);
            if (overflow) throw Error('Document overflows at ' + page.url());
            fs.mkdirSync(path.join(root, directory), {recursive: true});
            await page.screenshot({path: path.join(root, directory, name + '.jpg'), type: 'jpeg', quality: 87, animations: 'disabled'});
            console.log('PASS browser ' + directory + '/' + name);
        }

        async function signIn(email, route = '/login') {
            await page.goto(base + route);
            await page.getByLabel('Email address').fill(email);
            await page.getByLabel('Password').fill(secret);
            await page.getByRole('button', {name: 'Sign in', exact: true}).click();
        }

        await capture('customer','01-home','/');
        await capture('customer','02-shop','/shop?q=Terra');
        await capture('customer','03-details','/product/1');
        await capture('customer','04-sign-in','/login');
        await capture('customer','05-register','/register');
        const email = 'screenshots-' + Date.now() + '@haven.test';
        await page.getByLabel('First name').fill('Demo');
        await page.getByLabel('Last name').fill('Shopper');
        await page.getByLabel('Email address').fill(email);
        await page.getByLabel('Password').fill(secret);
        await page.getByRole('button', {name: 'Save'}).click();
        await signIn(email);
        await page.goto(base + '/product/1');
        await page.getByRole('button', {name: 'Add to cart'}).click();
        await capture('customer','06-cart');
        await page.getByRole('link', {name: /Checkout/}).click();
        await page.getByLabel('Shipping address').fill('24 Demo Avenue, Alexandria');
        await page.getByText('Have a promo code?', {exact: true}).click();
        await page.getByLabel('Promo code').fill('HAVEN10');
        await page.getByRole('button', {name: 'Review total'}).click();
        await capture('customer','07-checkout');
        await page.getByRole('button', {name: 'Place order'}).click();
        await capture('customer','08-confirmation');
        await capture('customer','09-orders','/orders');
        await page.locator('tbody a').first().click();
        await capture('customer','10-order-detail');
        await capture('customer','11-profile','/account');
        await page.setViewportSize({width:390,height:844});
        await capture('customer','12-mobile-home','/');
        await page.goto(base + '/shop');
        await page.locator('details.filters > summary').click();
        await capture('customer','13-mobile-catalog');
        await page.setViewportSize(desktop);
        await page.getByRole('button', {name:'Dark mode'}).click();
        await capture('customer','14-dark-mode','/');
        await page.getByRole('button', {name:'Dark mode'}).click();
        await page.locator('.account-menu > summary').click();
        await page.getByRole('button', {name:'Sign out'}).click();
        await capture('admin','00-admin-sign-in','/admin/login');
        await signIn('admin@haven.test', '/admin/login');

        for (const [name, route] of [
            ['01-dashboard','/admin/'], ['02-products','/admin/products'], ['03-add-product','/admin/products/new'],
            ['04-edit-product','/admin/products/1/edit'], ['05-categories','/admin/categories'],
            ['06-inventory','/admin/inventory'], ['07-low-stock','/admin/inventory?level=low'],
            ['08-out-of-stock','/admin/inventory?level=out'], ['09-suppliers','/admin/suppliers'],
            ['10-add-supplier','/admin/suppliers/new'], ['11-edit-supplier','/admin/suppliers/1/edit'],
            ['12-supplier-orders','/admin/supplier-orders'], ['13-new-supplier-order','/admin/supplier-orders/new?supplier_id=1'],
            ['14-supplier-order-details','/admin/supplier-orders/1'], ['15-promo-codes','/admin/promos'],
            ['16-add-promo','/admin/promos/new'], ['17-edit-promo','/admin/promos/1/edit'],
            ['18-sales','/admin/reports/sales'], ['19-top-customers','/admin/reports/customers'],
            ['20-best-sellers','/admin/reports/products'], ['21-pending','/admin/reports/pending'],
            ['22-promo-usage','/admin/reports/promos'], ['23-add-category','/admin/categories/new'],
            ['24-edit-category','/admin/categories/1/edit'],
            ['26-received-supplier-order','/admin/supplier-orders/3'],
        ]) await capture('admin',name,route);
        await page.setViewportSize({width:390,height:844});
        await capture('admin','25-mobile-inventory','/admin/inventory');
        if (errors.length) throw Error(errors.join('\n'));
        console.log('PASS browser checks: no page exceptions, failed responses, broken images or document overflow');
    } finally {
        await browser.close();
    }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
