local labelDeltaWidth = 10
-------------------------------------------- ActivityNeutralKingdomCell Start --------------------------------------------
local ActivityNeutralKingdomCell = class("ActivityNeutralKingdomCell", function()
    return cc.Layer:create()
end)

function ActivityNeutralKingdomCell:create(idx)
    local ret = ActivityNeutralKingdomCell.new()
    Drequire("game.NeutralLand.ActivityNeutralKingdomCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret.ui.m_touchlayer:setTouchEnabled(true)
    ret.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
    ret.ui.m_touchlayer:setSwallowsTouches(false)
    self.m_startTouchPt = cc.p(0,0)
    return ret
end

function ActivityNeutralKingdomCell:refreshCell(info , idx)
	dump(info , "ActivityNeutralKingdomCell cjy")		
	-- 	(sfs_object)
	-- 		(int) owner: 2
	-- 		(int) worldid: 2
	-- 		(int) type: 160017
	-- 		(int) stage: 4

	self.m_info = info
	local worldid = info.worldid
    local type = info.type
    local owner = info.owner or -1
    local neutralType = tonumber(info.lv) -- 矿脉等级（终极、高级、基础）
    -- local nameText = _lang("165160") .. "（" ..getLang("165616").. worldid .. "）"
    local nameText = _lang("165160") .. getLang("9200866", "#" .. tostring(worldid))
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
    -- local productionText = _lang_1("165173", _lang(tostring(type))) --"主要产出：石头" --注意这里type修改为了直接返回dialogId
    local productionText = getLang("165173") 
    -- local ownerText = _lang_1("165174", "（" .._lang("").. owner .. "）") --"当前归属：#1001"
    -- local ownerText = "(#" .. owner .. ")" --"当前归属：#1001"

    local ownerText = getLang("9200867", "#" .. tostring(owner)) --9200867={0}占领成功
    -- 优化占领时间
    if CCCommonUtilsForLua:isFunOpenByKey("neutral_countdown") then
        if self.m_info.stage == "2" then -- 争夺中
            if info.occupying and tonumber(info.occupying) > 0 then
                self.occupying = tonumber(info.occupying)
                if tonumber(info.occupying) == worldid then  -- 自己国家的，显示防守
                    ownerText = getLang("9200918", "#" .. tostring(owner))
                else -- 他国，正在摧毁中
                    if info.endTime and tonumber(info.endTime) > 0 then
                        self.occupyEndTime = tonumber(info.endTime)
                        self:updateOccupyTime(0)
                    end
                end
            end
        elseif self.m_info.stage == "3" or self.m_info.stage == "4" then --争夺结束
            if worldid == owner then -- 防守成功
                ownerText = getLang("5200281", "#" .. tostring(owner)) --5200281={0}防守成功
            else -- 占领成功
                ownerText = getLang("9200867", "#" .. tostring(owner)) --9200867={0}占领成功
            end
        else
            ownerText = ""
        end
    end

    self.ui.m_serverLabel:setString(ownerText)
    self.ui.m_nameLabel:setString(nameText)
    -- self.ui.m_stageLabel:setString(getLang("165445"))
    if neutralType then 
        local scoreBonusVec = string.split(NeutralLandManager.scoreBonus, "|")
        local scoreBonus = 0
        for i=1, #scoreBonusVec do
            local tmpVec = string.split(scoreBonusVec[i], ";")
            if #tmpVec == 2 then 
                if tonumber(tmpVec[1]) == neutralType then 
                    scoreBonus = tonumber(tmpVec[2])
                    break
                end
            end
        end
        if scoreBonus > 0 then 
            self.ui.m_bonusLabel:setString(getLang("165823", tostring(scoreBonus).."%"))
        end
        if neutralType == 1 then
            self.ui.m_typeLabel:setString(getLang("165820")) -- 终极
        elseif neutralType == 2 then 
            self.ui.m_typeLabel:setString(getLang("165821")) -- 高级
        elseif neutralType == 3 then 
            self.ui.m_typeLabel:setString(getLang("165822")) -- 基础
        end
    end

    self.ui.m_productionInfoLabel:setString(stageText)
    self.ui.m_productionLabel:setString(productionText)
    -- self.ui.m_ownerLabel:setString(ownerText)
    self.ui.m_ownerInfoLabel:setString(getLang(type))
    -- self.ui.m_productionInfoLabel:setPositionX(self.ui.m_stageLabel:getPositionX() + self.ui.m_stageLabel:getContentSize().width + labelDeltaWidth)
    self.ui.m_ownerInfoLabel:setPositionX(self.ui.m_productionLabel:getPositionX() + self.ui.m_productionLabel:getContentSize().width + labelDeltaWidth)

    local spr_cion = CCLoadSprite:call("createSprite", "activity_57131_list_cell_head_new.png")
    if spr_cion ~= nil then 
        spr_cion:setScale(0.45)
        self.ui.m_picNode:addChild(spr_cion)
    end

    -- 设置争夺时间
    if CCCommonUtilsForLua:isFunOpenByKey("neutralServer_time_segment") then
        if ((self.m_info.stage == "0" 
        or self.m_info.stage == "1" 
        or self.m_info.stage == "2")
        and tonumber(self.m_info.worldid) == self:getSelfSeverId()) 
        or ((self.m_info.stage == "3" 
        or self.m_info.stage == "4")
        and tonumber(self.m_info.owner) == self:getSelfSeverId()) then
            self.ui.m_nodeFightTime:setVisible(true)
            self.ui.m_lblFightTime:setString(NeutralLandManager.getOpenTimeStrByStage(tonumber(self.m_info.openStage)))
        else
            self.ui.m_nodeFightTime:setVisible(false)
        end
    end
end

function ActivityNeutralKingdomCell:getSelfSeverId()
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfServerId = playerInfo:getProperty("selfServerId")
    if playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
        selfServerId = playerInfo:getProperty("crossFightSrcServerId")
    end
    return selfServerId
end

function ActivityNeutralKingdomCell:onClickSetTime()
    if self.m_info.stage == "2" then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("9201281"))
    else
        local view = Drequire("game.NeutralLand.NeutralLandSetFightTimeView").create(self.m_info.openStage, self.m_info.isChoose)
        PopupViewController:addPopupView(view)	
    end
end

-- 摧毁倒计时
function ActivityNeutralKingdomCell:updateOccupyTime()
    if self.occupyEndTime and self.occupying then
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        if now < self.occupyEndTime then
            local timeLeft = self.occupyEndTime - now
            self.ui.m_serverLabel:setString(getLang("9200885", "#" .. tostring(self.occupying),CC_SECTOA(timeLeft) ))
        end
    end
end

function ActivityNeutralKingdomCell:onEnter()
    self.ui.m_touchlayer:setTouchEnabled(true)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateOccupyTime(dt) end, 1, false)
end

function ActivityNeutralKingdomCell:onExit()
    self.ui.m_touchlayer:setTouchEnabled(false)
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
    
end

function ActivityNeutralKingdomCell:onClickBtn(  )
	self:goToMine()
end

function ActivityNeutralKingdomCell:goToMine()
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

function ActivityNeutralKingdomCell:checkCdTime()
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

function ActivityNeutralKingdomCell:isClickOnBtnSetTime(x, y)
    local isOn = false
    if isTouchInside(self.ui.m_touchlayer, x, y) and self.ui.m_nodeFightTime:isVisible() and isTouchInside(self.ui.m_btnSetTime, x, y) then
        isOn = true
    end
    return isOn
end


function ActivityNeutralKingdomCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if (not isTouchInside(self.ui.m_touchlayer, x, y) or self:isClickOnBtnSetTime(x, y)) then 
        return false
    end
    if (self.ui.m_touchlayer and isTouchInside(self.ui.m_touchlayer, x, y)) then
        self:setScale(0.98)
        return true
    end
    return false
end

function ActivityNeutralKingdomCell:onTouchMoved(x, y)
    
end
function ActivityNeutralKingdomCell:onTouchEnded(x, y)
    if type(x) == "table" or self:isClickOnBtnSetTime(x, y) then
        return
    end
    self:setScale(1)
    local dis = 10
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > dis) then
        return
    end
    self:onClickBtn()
end
-------------------------------------------- ActivityNeutralKingdomCell End --------------------------------------------

return ActivityNeutralKingdomCell