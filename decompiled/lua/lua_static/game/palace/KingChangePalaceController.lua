
-- 王座装扮 控制器
-- 服务器接口文档 http://10.1.3.209:8181/docs/a/a-1drs1gs4d961j

local KingChangePalaceController = class("KingChangePalaceController")
local _instance = nil

-- test是服务器调试发放皮肤的接口，开发测试时可以打开用
-- local ttcmd = class("ttcmd", LuaCommandBase)
-- function ttcmd.create()
--     local ret = ttcmd.new()
--     ret:initWithName("throne.test")
--     ret:send()
-- end

-- function ttcmd:handleReceive(dict)
--     Dprint("ttcmd:handle data+++")
--     local tbl = self:parseMsg(dict)
--     dump(tbl)
--     return true
-- end

-- 获取王座装饰的所有服务器数据
local KingPalaceListCmd = class("KingPalaceListCmd", LuaCommandBase)
function KingPalaceListCmd.create()
    -- ttcmd.create()
    local ret = KingPalaceListCmd.new()
    ret:initWithName("throne.list")
    ret:send()
end

function KingPalaceListCmd:handleReceive(dict)
    Dprint("KingPalaceListCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    dump(tbl)
    KingChangePalaceController.getInstance():setData(tbl)
    return true
end


-- 更换王座皮肤的请求

local KingPalaceChangeCmd = class("KingPalaceChangeCmd", LuaCommandBase)
function KingPalaceChangeCmd.create(skinId)
    local ret = KingPalaceChangeCmd.new()
    ret:initWithName("throne.change")
    ret:putParam("skinId",CCString:create(skinId))
    ret:send()
end

function KingPalaceChangeCmd:handleReceive(dict)
    Dprint("KingPalaceChangeCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    dump(tbl)
    KingChangePalaceController.getInstance():updateSkin(tbl)
    return true
end


------------------ to c++ ---------------------

-- C++ 从这里获取是否显示 装扮按钮
function canShowKingChangePalaceIcon()
    return CCCommonUtilsForLua:isFunOpenByKey("throne_skin")
end

-- c++ 从这里获得装扮按钮的 icon 字符串
function getKingChangePalaceIconName()
    return KingChangePalaceController.getInstance():getStrIcon()
end

-- c++ 从这里获取装扮按钮的标题文本（多语言id）
function getKingChangePalaceTitle()
    return KingChangePalaceController.getInstance():getTitle()
end

-- c++ 从这里获取王座皮肤的偏移值
function getKingChangePalaceOffset(name)
    return KingChangePalaceController.getInstance():getOffset(name)
end

------------------ 本地逻辑 ---------------------

-- self.curUseSkinId 当前所使用的皮肤id
-- self.skins 服务器所传递过来的皮肤列表
local KingChangePalaceIcon = "king_palace.png" -- "king_change_palace_icon.png"

function KingChangePalaceController.getInstance()
    if _instance == nil then
        _instance = KingChangePalaceController.new()
        _instance:initDyRes()
    end
    return _instance
end

--初始化（加载）动态资源
function KingChangePalaceController:initDyRes()
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)
    -- CCLoadSprite:call("loadDynamicResourceByName", "KingChangePalace_face")
end

function KingChangePalaceController:setData(data)
    if data == nil then
        return
    end
    self.curUseSkinId = tostring(data.useSkinId)
    self.curSelectSkinId = self.curUseSkinId
    self.skins = {}
    --将服务器的皮肤id和本地配置的皮肤id做交集处理
    local configSkins = CCCommonUtilsForLua:getGroupByKey("throne_skin") or {}
    
    for k, v in pairs(data.throneList) do
        local serverSkinId = tostring(v.id)
        local configData = table.find(configSkins, function ( cur )
            return cur.id == serverSkinId
        end)
        if configData then
            local skinData = {}
            skinData.id = serverSkinId
            skinData.endTime = tonumber(v.endTime)
            skinData.name = configData.name
            skinData.picture = configData.picture
            skinData.order = configData.order
            skinData.effectIds = string.split(v.effect)
            skinData.effectLangs = string.split(configData.effect, ';')
            skinData.effectValues = string.split(v.value, ';')
            table.insert(self.skins, skinData)
        else
            Dprint("warning: Count found id( "..serverSkinId.." form serverSkinIds ) with database.")
        end
    end

----- 以下for循环为本地测试代码
    -- for k, v in pairs(configSkins) do
    --     local skinData = {}
    --         skinData.id = v.id
    --         skinData.name = v.name
    --         skinData.picture = v.picture
    --         skinData.order = v.order
    --         skinData.effectLangs = string.split(v.effect, ';')
    --         skinData.effectValues = string.split(v.value, ';')
    --         table.insert(self.skins, skinData)
    -- end

    --icon排序
    table.sort( self.skins, function (a, b)
        return a.order > b.order
    end)
    CCSafeNotificationCenter:postNotification("KingChangePalace_updateData")
end

function KingChangePalaceController:getSkins()
    return self.skins
end

function KingChangePalaceController:getCurUseSkinId()
    return self.curUseSkinId
end

function KingChangePalaceController:getCurSelectSkinId()
    return self.curSelectSkinId
end

--获取当前王座皮肤数据
function KingChangePalaceController:getCurUseSkin()
    return self:getSkinDataWithId(self.curUseSkinId)
end

--获取入口按钮标题
function KingChangePalaceController:getTitle()
    return "52247181"
end

--根据皮肤名称获取皮肤的偏移值
function KingChangePalaceController:getOffset(data)
    local configSkins = CCCommonUtilsForLua:getGroupByKey("throne_skin") or {}
    for _, v in pairs(configSkins) do
        if v.picture == data.name then 
            return v.offset
        end
    end
    return "215,45"
end

-- 当前玩家能否是国王
function KingChangePalaceController:isKing()
    return GlobalData:call("getPlayerInfo"):getProperty("officer") == "216000"
end

-- 获取王座皮肤入口icon
function KingChangePalaceController:getStrIcon()
    return KingChangePalaceIcon
end

function KingChangePalaceController:getObjIcon()
   self:initDyRes()
    return CCLoadSprite:call("createSprite", KingChangePalaceIcon)
end

-- 显示王座装扮界面
function KingChangePalaceController:createView()
    if isCrossServerNow() then 
        LuaController:call("showTipsView", getLang("52247185"))
        return 
    end
    local view = Drequire("game.palace.KingChangePalaceView"):create()
    PopupViewController:addPopupInView(view)
end

-- 选择使用新的王座皮肤
function KingChangePalaceController:changeSelectSkin(skinId)
    self.curSelectSkinId = skinId
    CCSafeNotificationCenter:postNotification("KingChangePalace_changeSelectSkin")
end

function KingChangePalaceController:sendSelectNewSkin()
    KingPalaceChangeCmd.create(self.curSelectSkinId)

    --以下是本地测试代码
    -- self:updateSkin(self.curSelectSkinId)
end

-- 用户更新王座皮肤后，网络接口回调此函数
function KingChangePalaceController:updateSkin(data)
    local skinId = data.useSkinId
    if self.curUseSkinId == skinId then return end
    --更改了王座皮肤，更新图像
    self.curUseSkinId = skinId
    CCSafeNotificationCenter:postNotification("KingChangePalace_updateSkin")
end

-- 获取所有的王座皮肤信息
function KingChangePalaceController:getAllPalaces()
    KingPalaceListCmd.create()
end

function KingChangePalaceController:getSkinDataWithId(id)
    local curSkinData = table.find(self.skins, function (cur)
        return cur.id == id
    end)
    return curSkinData
end

function KingChangePalaceController:getCurSelectSkinData()
    return self:getSkinDataWithId(self.curSelectSkinId)
end

return KingChangePalaceController