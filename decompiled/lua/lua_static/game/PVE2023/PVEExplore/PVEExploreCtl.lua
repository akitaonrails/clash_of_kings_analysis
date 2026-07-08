--pve 探索控制类
local PVEExploreCtl = class("PVEExploreCtl")
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")

local _PVEExploreCtlInstance = nil

function PVEExploreCtl.getInstance()
    if not _PVEExploreCtlInstance then
        _PVEExploreCtlInstance = PVEExploreCtl.new()
    end
    return _PVEExploreCtlInstance
end
function PVEExploreCtl:ctor()
    self.eventData = {}
    self:schedule()
end


--PVE推送探索结果
function PVEExploreCtl:pushPVEExploreResult(data)
    dump(data,"PVEExploreCtl:pushPVEExploreResult----")
    if data.uuid and data.uuid ==  self.eventData.uuid then
        return
    end
    self.eventData = data
end
--完成探索
function PVEExploreCtl:reqExploreFinish(operate,par,callBack)
    local param = {{"operate",CCInteger:create(operate)}}
    if par then
        table.insert(param,{"par",CCString:create(par)})
    end
    utils.requestServer( 'userPVE.finish', 
    param, nil, function ( tbl )
        -- dump(tbl,"PVEExploreCtl:reqExploreFinish----", 10)
        self.eventData = {}
        if callBack then
            callBack(tbl)
        else
            if not table.isNilOrEmpty(tbl.rewardArr ) then
                createTableFlyReward(tbl.rewardArr )
            end

            if tbl.isWin then
                -- local str = tbl.isWin and "105117" or "105118"
                -- CCCommonUtilsForLua:call("flyHint", "", "", getLang(str))
            end
        end
       
    end ,nil)
end
function PVEExploreCtl:reqEventData()
    utils.requestServer( 'userPVE.data', 
    {}, nil, function ( tbl )
    
        self.eventData = tbl
    end ,nil)
end

function PVEExploreCtl:reqDungeonData()
    utils.requestServer( 'userPVE.tData', {}, nil, function ( tbl )
        -- dump(tbl, "userPVE.tData", 10)
        gNotifierCenter:trigger("PVEDungeonView:updateView", tbl)
    end ,nil)
end

function PVEExploreCtl:reqOpenDungeonBox(boxIndex)
    local param = {{"boxIndex",CCInteger:create(boxIndex)}}
    utils.requestServer( 'userPVE.tOpenBox', param, nil, function ( tbl )
        -- dump(tbl, "userPVE.tOpenBox", 10)
        if not table.isNilOrEmpty(tbl.reward ) then
            local items = {}
            for k, v in pairs(tbl.reward) do
                local tmp = {}
                tmp.value = v
                if atoi(v.type) == 5 then
                    v.type = tostring(RewardTypeConfig.R_PVE_EQUIP)
                end
                tmp.type = v.type
                table.insert(items, tmp)
            end
            createTableFlyReward(items)
        end

        for k,v in ipairs (tbl.openMapArray or {}) do
            if atoi(boxIndex) == atoi(v.index) then
                gNotifierCenter:trigger("PVEDungeonBoxCell:showOpenAni", v)
            end
        end

        gNotifierCenter:trigger("PVEDungeonView:updateView", tbl)
    end ,nil)
end

--luaxml_pve_map_event事件表
function PVEExploreCtl:getEventConfig(id)
    if not self.eventConfig then
       self.eventConfig = luaXmlController:getGroupByKey("luaxml_pve_map_event")
    end
    return  self.eventConfig[id] or {}
 end

function PVEExploreCtl:getEventData()
    return  self.eventData 
end
function PVEExploreCtl:schedule()
    if self.entry then
        return 
    end
    local function update(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end
function PVEExploreCtl:update(dt)
    local instance =  PVEMapController:call("getInstance")
    local isInitWorld = instance:call("getIsInitWorld")
    if not isInitWorld then
        return
    end
    if table.isNilOrEmpty(self.eventData) then
        return
    end
    if self.eventData.isDoing then
        return
    end
    --约定只能有一个未完成的事件
    local data = self.eventData
    data.isDoing = true
    local type = tonumber(data.eventType)
    if type == PVEMapConst.EVENT_TYPE.MINIGAME then
        local view = Drequire("game.PVE2023.PVEExplore.PVEMiniGameView"):create(data)
        PopupViewController:addPopupView(view)
    elseif type == PVEMapConst.EVENT_TYPE.REWARD then
        local view = Drequire("game.PVE2023.PVEExplore.PVERewardView"):create(data)
        PopupViewController:addPopupView(view)
    elseif  type == PVEMapConst.EVENT_TYPE.MONSTER 
    or type == PVEMapConst.EVENT_TYPE.MONSTERNEW then
        local view = Drequire("game.PVE2023.PVEExplore.PVEMonsterView"):create(data)
        PopupViewController:addPopupView(view)
    elseif  type ==  PVEMapConst.EVENT_TYPE.TROOP or type ==  PVEMapConst.EVENT_TYPE.EMPTY then
        local view = Drequire("game.PVE2023.PVEExplore.PVEDialogView"):create(data)
        PopupViewController:addPopupView(view)
    elseif  type ==  PVEMapConst.EVENT_TYPE.DUNGEON then
        local view = Drequire("game.PVE2023.PVEExplore.PVEDungeonView"):create(data)
        PopupViewController:addPopupView(view)
    end
end

function PVEExploreCtl:getPveDungeonsActionLevelStr(eventId, actionPoint)
    local levelStr = ""
    local eventConfig = self:getEventConfig(eventId)
    local index = 1
    if not string.isNilOrEmpty(eventConfig.para3)
    and not string.isNilOrEmpty(eventConfig.para5) then
        local tbl1 = string.split(eventConfig.para3, ";")
        local tbl2 = string.split(eventConfig.para5, "|")
        
        for k, v in ipairs(tbl1 or {}) do
            if actionPoint > atoi(v) then
                index = k + 1
            end
        end
        index = math.min(index, #tbl2)
        return tbl2[index] or "", index
    end
    return levelStr, index
end

function PVEExploreCtl:unSchedule()
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end
function PVEExploreCtl:purge()
    unSchedule()
    _PVEExploreCtlInstance = nil
end

return PVEExploreCtl
