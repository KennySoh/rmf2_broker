// webpack.config.js
const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');
const CopyPlugin=require("copy-webpack-plugin")
const NodePolyfillPlugin = require("node-polyfill-webpack-plugin")

module.exports = {
    entry: path.join(__dirname, "src", "index.tsx"),
    output: {
      path:path.resolve(__dirname, "static")
    },
    plugins: [
      new NodePolyfillPlugin(),
      new HtmlWebpackPlugin({
        template: path.join(__dirname, "src", "index.html"),
      }),
      new CopyPlugin({
        patterns: [
          { from: path.join(__dirname,"resource"), to: path.join(__dirname,"static") },
        ],
      }),
    ],
    resolve: {
      extensions: ['.tsx', '.ts', '.js'] ,
        modules: [
          /* assuming that one up is where your node_modules sit,
             relative to the currently executing script
          */
          path.join(__dirname, '../node_modules')
        ],
        fallback: { "stream": require.resolve("stream-browserify") }
    },
    
    module: {
      rules: [
        // `js` and `jsx` files are parsed using `babel`
        {
          test: /\.(js|jsx)$/, 
          exclude: /node_modules/,
          use: ["babel-loader"],
        },
      // `ts` and `tsx` files are parsed using `ts-loader`
        { 
          test: /\.(ts|tsx)$/, 
          loader: "ts-loader" 
        },
        { 
          test: /\.css$/i,
          use: ["style-loader", "css-loader"],
        }
        ,
        { 
          test: /\.(json)$/, 
          loader: "json-loader" 
        }

      ],
    },
};