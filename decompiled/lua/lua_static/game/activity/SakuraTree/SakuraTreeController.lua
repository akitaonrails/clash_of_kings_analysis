local SakuraTreeController = class("SakuraTreeController")

--------------------------------------- 消息部分逻辑 Start ---------------------------------------
-- 放置樱花树
local sukuraTreePlace = class("sukuraTreePlace", LuaCommandBase)
function sukuraTreePlace.create(callBack, index)
    local ret = sukuraTreePlace.new()
    ret:initWithName("sakuratree.plant")
    ret._callBack = callBack
    ret:putParam("pointId", CCInteger:create(index))
    dump(index, " sukuraTreePlace.create() ~~~~~~~~~~")
    return ret
end

function sukuraTreePlace:handleReceive(dict)
    dump(" sukuraTreePlace.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "sukuraTreePlace data is: ")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- 移动樱花树
local sukuraTreeMove = class("sukuraTreeMove", LuaCommandBase)
function sukuraTreeMove.create(callBack, index)
    local ret = sukuraTreeMove.new()
    ret:initWithName("sakuratree.move")
    ret._callBack = callBack
    ret:putParam("targetPointId", CCInteger:create(index))
    dump(index, " sukuraTreeMove.create() ~~~~~~~~~~")
    return ret
end

function sukuraTreeMove:handleReceive(dict)
    dump(" sukuraTreeMove.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "sukuraTreeMove data is: ")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- 樱花树活动信息
local sakuraActivityInfo = class("sakuraActivityInfo", LuaCommandBase)

function sakuraActivityInfo.create(callBack)
    local ret = sakuraActivityInfo.new()
    ret:initWithName("sakuratree.info")
    ret._callBack = callBack
    return ret
end

function sakuraActivityInfo:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
    end
    dump(tbl, "sakuraActivityInfo data is: ")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- 樱花树祈福
local sakuraBlessCmd = class("sakuraBlessCmd", LuaCommandBase)

function sakuraBlessCmd.create(callBack, num)
    local ret = sakuraBlessCmd.new()
    ret:initWithName("sakuratree.pray")
    ret:putParam("useEnergy", CCInteger:create(num))
    ret._callBack = callBack
    return ret
end

function sakuraBlessCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
    end
    dump(tbl, "sakuraBlessCmd data is: ")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- 樱花树采集
local sakuraCollectCmd = class("sakuraCollectCmd", LuaCommandBase)

function sakuraCollectCmd.create(callBack)
    local ret = sakuraCollectCmd.new()
    ret:initWithName("sakuratree.collect")
    ret._callBack = callBack
    return ret
end

function sakuraCollectCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
    end
    dump(tbl, "sakuraCollectCmd data is: ")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- 樱花树详情
local sakuraDetailCmd = class("sakuraDetailCmd", LuaCommandBase)

function sakuraDetailCmd.create(callBack, index)
    local ret = sakuraDetailCmd.new()
    ret:initWithName("sakuratree.detail")
    ret:putParam("detailPointId", CCInteger:create(index))
    ret._callBack = callBack
    return ret
end

function sakuraDetailCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
    end
    dump(tbl, "sakuraDetailCmd data is: ")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- 樱花树幸运
local sakuraLuckCmd = class("sakuraLuckCmd", LuaCommandBase)

function sakuraLuckCmd.create(callBack)
    local ret = sakuraLuckCmd.new()
    ret:initWithName("sakuratree.luck")
    ret._callBack = callBack
    return ret
end

function sakuraLuckCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
    end
    dump(tbl, "sakuraLuckCmd data is: ")
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

--------------------------------------- 消息部分逻辑 Ended ---------------------------------------

function SakuraTreeController:getSakuraTreeNode()
    local sprNode = nil
    local nodeType = 0
    if DynamicResourceController2:call("checkDynamicResource", "SamuraiShodown_face") then
        local pic = "World_SakuraTree_1.png"
        sprNode = CCLoadSprite:call("createSprite", pic)
        sprNode:setAnchorPoint(cc.p(0.5, 0))
        nodeType = 2
    end

    if sprNode == nil then
        loadLuaResource("Imperial/Imperial_22.plist")
        sprNode = CCLoadSprite:createSprite("pic443000_2.png")
        sprNode:setAnchorPoint(cc.p(0.5, 0))
        sprNode:setPosition(cc.p(-20, -40))
        nodeType = 2
    end

    if sprNode == nil then
        sprNode = cc.Node:create()
    end

    return sprNode, nodeType
end

function SakuraTreeController:startPlaceCmd(index)
    local function callBack(data)
        dump(data, "SakuraTreeController:startPlaceCmd")
        -- 更新资源
        GlobalDataCtr.updateResourceInfo(data.resource or {})
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(self.m_placeIndex))
    end
    self.m_placeIndex = index
    local cmd = sukuraTreePlace.create(callBack, index)
    cmd:send()
end

function SakuraTreeController:startMoveCmd(index)
    local function callBack(data)
        dump(data, "SakuraTreeController:startMoveCmd")
        -- 更新资源
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
    end
    self.m_placeIndex = index
    local cmd = sukuraTreeMove.create(callBack, index)
    cmd:send()
end

function SakuraTreeController:sakuraActivityInfoCmd()
    local function callBack(data)
        self.m_sakuraActivityInfo = data
        CCSafeNotificationCenter:call("postNotification", "MSG_SAKURA_ACTIVITIES_DATA")
    end
    local cmd = sakuraActivityInfo.create(callBack)
    cmd:send()
end

function SakuraTreeController:getActivityInfo()
    return self.m_sakuraActivityInfo
end

function SakuraTreeController:sakuraBlessCmd(num)
    local function callBack(data)
        if data.reward then
            local allRewards = {}
            for k, v in pairs(data.reward) do
                allRewards[#allRewards + 1] = v
            end
            createTableFlyReward(allRewards)
        end
        if data.sakuraTree then
            self.m_sakuraActivityInfo.sakuraTree = data.sakuraTree
            CCSafeNotificationCenter:call("postNotification", "MSG_SAKURA_ACTIVITIES_DATA")
        end
    end
    local cmd = sakuraBlessCmd.create(callBack, num)
    cmd:send()
end

function SakuraTreeController:sakuraCollectCmd()
    local function callBack(data)
        if data.collectEnergy then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600251") .. data.collectEnergy .. getLang("4515007"))
        end
        if data.sakuraTree then
            self.m_sakuraActivityInfo.sakuraTree = data.sakuraTree
            CCSafeNotificationCenter:call("postNotification", "MSG_SAKURA_ACTIVITIES_DATA")
        end
    end
    local cmd = sakuraCollectCmd.create(callBack)
    cmd:send()
end

function SakuraTreeController:sakuraDetailCmd(index)
    local function callBack(data)
        self.m_sakuraDetailInfo = data
        CCSafeNotificationCenter:call("postNotification", "MSG_SAKURATREE_DETAIL_DATA")
    end
    local cmd = sakuraDetailCmd.create(callBack, index)
    cmd:send()
end

function SakuraTreeController:getDetailInfo()
    return self.m_sakuraDetailInfo
end

function SakuraTreeController:sakuraLuckCmd()
    local function callBack(data)
        if data.collectEnergy then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600251") .. data.collectEnergy .. getLang("4515007"))
        end
        if data.sakuraTree then
            self.m_sakuraActivityInfo.sakuraTree = data.sakuraTree
            CCSafeNotificationCenter:call("postNotification", "MSG_SAKURA_ACTIVITIES_DATA")
        end
    end
    local cmd = sakuraLuckCmd.create(callBack)
    cmd:send()
end

return SakuraTreeController
