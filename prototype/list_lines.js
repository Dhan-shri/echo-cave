const {JSDOM} = require('jsdom');
const fs = require('fs');
const dom = new JSDOM(fs.readFileSync(process.argv[2],'utf8'), {runScripts:'dangerously', pretendToBeVisual:true});
const lines = dom.window.echoLines();
fs.writeFileSync(process.argv[3], JSON.stringify(lines, null, 1));
console.log(lines.length, 'lines');
process.exit(0);
