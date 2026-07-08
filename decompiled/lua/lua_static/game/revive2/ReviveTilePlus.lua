--[[ 
    流亡者之塔-世界上功能按钮
    2019.4.12   Awen
 ]]
local ReviveTile = class("ReviveTile",
    function()
        return NewBaseTileLuaInfo:comFunc("create", 0)
    end
)
ReviveTile.__index = ReviveTile

function ReviveTile:create(params)
    local view = ReviveTile.new()
    if view:initView(params) == true then
        return view
    end
    return nil
end

function ReviveTile:initView(params)
    Dprint("ReviveTile:initView")
	CCLoadSprite:call("loadDynamicResourceByName", "Revive2_face")
    if nil == params then
        return false
    end

    -- 开关
    if (not CCCommonUtilsForLua:isFunOpenByKey("graveyard")) then
        return false
    end

    local dict = CCDictionary:create()
    self.params = params
    dict:setObject(params, "1")
    self:comFunc("setCityInfo", dict)
    self.funcTable = {}

    dict:setObject(CCBool:create(true),"1")
    if self:call("initTile", true) == false then
        return false
    end
    
    local cityName = self.params:getProperty("cityName")
    self:call("setTitleString", getLang(cityName))
    self:call("setButtonCount", 1)
    self:call("setButtonName", 1, getLang("145002"))    --145002=进入
    self:call("setButtonState", 1, TileButtonState.ButtonGrave)

    local function infofun()
        if isCrossServerNow() == false then
            if DynamicResourceController2:call("checkDynamicResource", "Revive2_face") then
                CCLoadSprite:call("loadDynamicResourceByName", "Revive2_face")
                require("game.revive2.ReviveController").getInstance():openView()
            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091")) --E100091=领主大人，资源下载中，请稍后尝试操作。
            end
        end
        self:closeTile()
    end

    local funInfo = cc.CallFunc:create(infofun)
    self:call("setButtonCallback", 1, funInfo)
    self.funcTable[1] = funInfo
    self:call("addToParent",0)
    return true
end

function ReviveTile:closeTile()
    self.funcTable = nil
    self:call("closeThis")
end

return ReviveTile