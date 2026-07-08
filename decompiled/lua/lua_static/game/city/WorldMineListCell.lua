--@author: mm
--@date: 2017-01-06

--pre decl
-- local math = math
-- local print = print
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local cc = cc
-- local tostring = tostring
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2

--class
local WorldMineListCell = class("WorldMineListCell",
    function()
        -- return CCTableViewCell:new()
        -- return cc.LayerColor:create()
        return cc.Layer:create()
    end
)

--fields
WorldMineListCell.m_index = 0
WorldMineListCell.m_info = nil --{stage,worldid,type,owner}
WorldMineListCell.m_bgImage = nil
WorldMineListCell.m_nameLabel = nil
WorldMineListCell.m_stageLabel = nil
WorldMineListCell.m_productionLabel = nil
WorldMineListCell.m_ownerLabel = nil
WorldMineListCell.m_touchNode = nil
WorldMineListCell.m_beganPoint = nil

--functions
function WorldMineListCell:create(index, info) -- WorldMineListCell-int/dictTable
    local view = WorldMineListCell.new()
    if view:initView(index, info) == false then
        return nil
    end
    return view
end

function WorldMineListCell:initView(index, info)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/WorldMineListCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("WorldMineListCell loadccb error")
        return false
    else
        Dprint("WorldMineListCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    local ndSize = nodeccb:getContentSize()
    Dprint("WorldMineListCell ndsize=", ndSize.width, ndSize.height)
    self:setContentSize(cc.size(540, 92))
    local sfSize = self:getContentSize()

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    self:refreshView(index, info)

    return true
end

function WorldMineListCell:onEnter()
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function WorldMineListCell:onExit()
    self:setTouchEnabled(false)
end

function WorldMineListCell:refreshView(index, info)
    self.m_index = index
    self.m_info = info

    if self.m_index % 2 == 0 then --0,2,...有底板
        self.m_bgImage:setVisible(true)
    else
        self.m_bgImage:setVisible(false)
    end

    local worldid = info.worldid
    local type = info.type
    local owner = info.owner or -1

    local nameText = _lang("165160") .. "#" .. worldid
    local stageText = ""
    if self.m_info.stage == "0" then
        type = "165207"
        stageText = _lang("165175") --"准备中"
    elseif self.m_info.stage == "1" then
        stageText = _lang("165175") --"准备中"
    elseif self.m_info.stage == "2" then
        stageText = _lang("165176") --"争夺中"
    elseif self.m_info.stage == "3" then
        stageText = _lang("165177") --"争夺已结束"
    elseif self.m_info.stage == "4" then
        stageText = _lang("165178") --"采集中"
    end
    local productionText = _lang_1("165173", _lang(tostring(type))) --"主要产出：石头" --注意这里type修改为了直接返回dialogId
    local ownerText = _lang_1("165174", "#" .. owner) --"当前归属：#1001"

    self.m_nameLabel:setString(nameText)
    self.m_stageLabel:setString(stageText)
    self.m_productionLabel:setString(productionText)
    self.m_ownerLabel:setString(ownerText)
end

function WorldMineListCell:onTouchBegan(x, y)
    Dprint("WorldMineListCell:onTouchBegan! x/y=", x, y)
    if (self.m_touchNode and isTouchInside(self.m_touchNode, x, y)) then
        Dprint("WorldMineListCell:onTouchBegan! hit touchnode!")
        self.m_beganPoint = cc.p(x, y)
        return true
    end
    return false
end

function WorldMineListCell:onTouchEnded(x, y)
    Dprint("WorldMineListCell:onTouchEnded")
    if (math.abs(y - self.m_beganPoint.y) >= 20 or math.abs(x - self.m_beganPoint.x) >= 20) then
        return
    end

    self:goToMine()
end

function WorldMineListCell:goToMine()
    MyPrint("WorldMineListCell:goToMine")
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        MyPrint("WorldMineListCell:goToMine playerInfo is nil")
        return
    end

    local selfServerId = playerInfo:getProperty("selfServerId")
    if playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
        return
    end

    MyPrint("WorldMineListCell:goToMine stage is "..tostring(self.m_info.stage))
    if self.m_info.stage == "1" then -- 准备中
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("165179"))
    elseif self.m_info.stage == "2" then -- 争夺中
        if not CCCommonUtilsForLua:isFunOpenByKey("neutral_server_main") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102517"))
            return
        end
        if not CCCommonUtilsForLua:isFunOpenByKey("neutral_server_fight") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102517"))
            return
        end

        if not self:checkCdTime() then
            return
        end

        local function confirmFunc()
            NeutralLandManager.enterNeutralLand(tonumber(self.m_info.worldid))
        end
        YesNoDialog:show(getLang("149007"), confirmFunc)
    elseif self.m_info.stage == "3" then -- 争夺结束
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("165180"))
    elseif self.m_info.stage == "4" then -- 采集中
        if not CCCommonUtilsForLua:isFunOpenByKey("neutral_server_main") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102517"))
            return
        end
        if not CCCommonUtilsForLua:isFunOpenByKey("neutral_server_collect") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102517"))
            return
        end       

        -- if tonumber(self.m_info.owner) ~= selfServerId then
        --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("165181"))
        --     return
        -- end

        if not self:checkCdTime() then
            return
        end
        
        local function confirmFunc()
            NeutralLandManager.enterNeutralLand(tonumber(self.m_info.worldid))
        end
        YesNoDialog:show(getLang("149008"), confirmFunc)
    end
end

function WorldMineListCell:checkCdTime()
    local now = LuaController:call("getTimeStamp")
    local cdTime = ActivityController:call("getInstance"):getProperty("m_neutralEnterCD") / 1000--进入中立地带的CD
    MyPrint("WorldMineListCell:checkCdTime cdTime is "..tostring(cdTime))
    MyPrint("WorldMineListCell:checkCdTime now is "..tostring(now))
    if cdTime > now then
        MyPrint("WorldMineListCell:checkCdTime left is "..tostring(cdTime - now))
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("165272", format_time(cdTime - now)))
        return false
    end
    return true
end

return WorldMineListCell


