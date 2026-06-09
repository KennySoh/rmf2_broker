const fs = require("fs")
const path=require("path")
const fn = path.basename(__filename)
const roots = fs.readdirSync(__dirname).filter(x=>x!==fn);
const nodeExternals = require('webpack-node-externals');

const root=".";

module.exports = {
    entry: `${root}/source/index.ts`,
    target: 'node',
    externals: [nodeExternals()],
    output: {
        filename: `target/index.js`, // output file
        path:path.resolve("."),
        libraryTarget: "commonjs"
    },
    resolve: {
        // Add in `.ts` and `.tsx` as a resolvable extension.
        extensions: ['.webpack.js', '.web.js', '.ts', '.tsx', '.js'],
        modules: ["./node_modules"]
        
    },
    
    resolveLoader: {
        //root: [`${root}/node_modules`],


    },
    module: {
        rules: [{
            // all files with a `.ts` or `.tsx` extension will be handled by `ts-loader`
            test: /\.tsx?$/,
            exclude: /node_modules/,
            use: [
                {
                    loader: 'ts-loader',
                }
            ]
        }]
    }, node:{
        __dirname:false,
        __filename:false
    }
};