import { all_status } from "@rmf/sharedlibrary";

export type SubscribeConfig = {
    /** Hierarchical selection of subscription */
    mode: "tree" | "none";
} | {
    /** Manual table field for subscription */
    mode: "table";
    /** The column name of the data field */
    field: {
        label: string;
        type: "string" | "number" | "integer" | "boolean";
    }[];
};

export type RootNode = KeyValuePair<{
    node?: "parent" | "child";
    name?: string;
    desc?: string;
}>;

export type subscribeOutput = {
    mode: "tree";
    display: RootNode;
} | {
    mode: "table";
    data: KeyValuePair<string | number | boolean>[];
} | {
    mode: "none";
};

/**
 * Data callback function when data stream receive a new data
 */

export type dataCallback = (type: string, id: string, topic:string, host:string, data: JSONObject|JSONArray|element_type[]|element_type |Buffer, timeStamp: Date, noCommit?: boolean) => void;



export type statusCallback = (type: "streamer" | "publisher" | "notify" | "storage" | "app" | "database", id: string, status: all_status, timestamp: Date) => void;
export type server_realtime_type =  KeyValuePair<KeyValuePair<element_type|null|undefined>>;


export interface CacheTemplate <DATA, STATUS> {
    data : KeyValuePair<DATA>
    status: KeyValuePair<STATUS>
}

export interface DataCacheTemplate extends CacheTemplate<KeyValuePair<JSONObject|JSONArray|element_type[]|element_type>,all_status> {
}
export interface AvailCacheTemplate extends CacheTemplate<boolean,boolean>{}
