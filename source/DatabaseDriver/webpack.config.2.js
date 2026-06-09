const path = require("path");
const { node } = require("webpack");
const root = __dirname;

const nodeExternals = require('webpack-node-externals');

const SOURCE=`${root}/source`;
const DEST  =`${root}/target`

const FILENAME = process.env.FILENAME?.length?process.env.FILENAME:"index"
const ACTUAL_DEST = path.join(DEST,FILENAME);


console.log({
    filename: path.basename(ACTUAL_DEST)+".js", // output file
    path: path.dirname(ACTUAL_DEST),
    libraryTarget: "commonjs"
},)
console.log(path.join(SOURCE,FILENAME+".ts"))

module.exports = {
    entry: path.join(SOURCE,FILENAME+".ts"),
    target: 'node',
    externals: [
        nodeExternals()
    ],
    output: {
        filename: path.basename(ACTUAL_DEST)+".js", // output file
        path: path.dirname(ACTUAL_DEST),
        libraryTarget: "commonjs"
    },
    resolve: {
        // Add in `.ts` and `.tsx` as a resolvable extension.
        extensions: ['.webpack.js', '.web.js', '.ts', '.tsx', '.js'],
        modules: [
            `${root}/node_modules`,
            'node_modules'
        ]
    },
    resolveLoader: {
        //root: [`${root}/node_modules`],
    },
    module: {
        rules: [{
            // all files with a `.ts` or `.tsx` extension will be handled by `ts-loader`
            test: /\.tsx?$/,
            use: [
                {
                    loader: 'ts-loader',
                }
            ]
        }]
    },node:{
        __dirname:false,
        __filename:false
    }
};

