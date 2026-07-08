local AllianceDailyPublishView = class("AllianceDailyPublishView",
    function()
        return PopupBaseView:create()
    end
)
AllianceDailyPublishView.__index = AllianceDailyPublishView

-- local AllianceDailyController = Drequire("game.alliance.AllianceDailyController").new()

-------------------------------------------- AllianceDailyCell Start --------------------------------------------
local AllianceDailyCell = class("AllianceDailyCell", function()
    return CCTableViewCell:new()
end)
local AllianceDailyCellSize = CCSize(640, 234)
function AllianceDailyCell:create(param)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)

    ccbiURL = "ccbi/AllianceDailyPublishCell_lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        Dprint("ActivityBankView loadccb error")
        return false
    end
    self:setContentSize(AllianceDailyCellSize)
    self:addChild(nodeccb)

    CCCommonUtilsForLua:setButtonTitle(self.m_sendBtn, getLang("134019")) -- 发布
    CCCommonUtilsForLua:setButtonTitle(self.m_speedBtn, getLang("104903")) -- 加速
    CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("137539")) -- 领取奖励
    CCCommonUtilsForLua:setButtonTitle(self.m_startBtn, getLang("134058")) -- 开始

    self.m_itemDesNode:setVisible(false)
    self:refresh(param)
    return self
end

function AllianceDailyCell:refresh(param)
    self.m_itemUuid = param.itemData
    self.m_viewType = param.viewType
    self:playAnimation(0)
    self:showData()
    -- self.itemData = param.itemData
    -- self.m_infoTxt:setString(getLang("151945", self.itemData.name, self.itemData.point))
end

function AllianceDailyCell:playAnimation(time)
    if time <= 0 then
        return
    end
    if time > numnow then
        self:setVisible(false)
    end

    self.m_touchNode:stopAllActions()
    self.m_touchNode:setScale(1)
    playAni=0
    local scaleTo1 = cc.ScaleTo:create(0.15,1,1.2)
    local scaleTo2 = cc.ScaleTo:create(0.15,1,0.0)
    local scaleTo3 = cc.ScaleTo:create(0.1,1,1)

    local function callback1() self:playTouchSearchAnim() end
    local call1 = cc.CallFunc:create(callback1)
    local delay = cc.DelayTime:create((time-1)*0.3)

    local function callback2() self:playTouchSearchAnim() end
    local call2 = cc.CallFunc:create(callback1)

    local sequence = cc.Sequence:create(
        delay, 
        scaleTo1,
        scaleTo2,
        call1,
        scaleTo3,
        call2)
    self.m_touchNode:runAction(sequence)
end

function AllianceDailyCell:callback()
    self:setVisible(true)
    if self.m_particle then
        self.m_particle:setVisible(false)
        self.m_shiningNode:removeAllChildren()
        self.m_particle = nil
    end
end


function AllianceDailyCell:getIconPic(str)
    if str == "134007" then
        return "daily_kingdoms.png"
    elseif str == "134008" then
        return "daily_dragon.png"
    elseif str == "134009" then
        return "daily_jazz.png"
    elseif str == "134010" then
        return "daily_forest.png"
    elseif str == "134011" then
        return "daily_shortmen.png"
    elseif str == "134006" then
        return "daily_pirate.png"
    else
        return "daily_pirate.png"
    end
end


function AllianceDailyCell:showData()

    if self.m_particle then
        self.m_particle:setVisible(true)
    end

    self.m_helplabel:setVisible(false)
    self.m_vanishTimeNode:setVisible(false)
    self.m_speedBtn:setVisible(false)
    self.m_rewardBtn:setVisible(false)
    self.m_startBtn:setVisible(false)
    self.m_sendBtn:setVisible(false)
    self.m_helpBtn:setVisible(false)
    self.m_sendStateTxt:setVisible(true)
    self.m_helpNode:setVisible(false)
    self.m_itemDesNode:setVisible(false)
    self.m_priceNode:setVisible(false)
    self.m_handsNode:setVisible(false)
    
    self.baseRwdId = {}
    self.baseRwdIdother = {}
    for i = 1, 6 do
        self.baseRwdId[i] = ""
        self.baseRwdIdother[i] = ""
    end

    local iconPath = ""
    local allianceCtr = AllianceDailyController:call("getInstance")
    if self.m_viewType == 1 then
        -- 自己待发送的宝藏
        local DailySendMap = allianceCtr:getProperty("DailySendMap")
        self.saveQuestInfo = DailySendMap[self.m_itemUuid]
        self.cellType = "1"
        self.m_sendBtn:setVisible(true)
        self.m_vanishTimeNode:setVisible(true)
        self.m_msgLabel:setString(CC_SECTOA(saveQuestInfo:getProperty("m_vanishTime")/1000))
        iconPath = self:getIconPic(saveQuestInfo:getProperty(m_nameid))
    elseif self.m_viewType == 2 then
        -- 已发送的宝藏
        local MyDailyMap = allianceCtr:getProperty("MyDailyMap")
        -- dump(MyDailyMap, "MyDailyMap is: ", 10)
        -- numnow = #MyDailyMap
        self.cellType = "2"
        self.saveQuestInfo = MyDailyMap[self.m_itemUuid]
        iconPath = self:getIconPic(saveQuestInfo:getProperty(m_nameid))
    elseif self.m_viewType == 3 then
        -- 可帮助的宝藏
        local DailyMap = allianceCtr:getProperty("DailyMap")
        -- dump(DailyMap, "DailyMap is: ", 10)
        self.cellType = "2"
        self.saveQuestInfo = DailyMap[self.m_itemUuid]
        local m_pic = self.saveQuestInfo:getProperty("m_pic")
        if m_pic ~= "" then
            self.m_iconNode:removeAllChildren()
            local head = CCLoadSprite:call("createSprite", m_pic..".png", CCLoadSpriteType_HEAD_ICON)
            if not head then
                CCLoadSprite:call("createSprite", "g044.png")
            end
            CCCommonUtilsForLua:setSpriteMaxSize(head, 120, false)
            self.m_iconNode:addChild(head)
            local m_picVer = self.saveQuestInfo:getProperty("m_picVer")
            if CCCommonUtilsForLua:call("isUseCustomPic", m_picVer) then
                if self.m_headImgNode then
                    self.m_headImgNode:call("initHeadImgUrl2", self.m_iconNode, CCCommonUtilsForLua:call("getCustomPicUrl", self.saveQuestInfo:getProperty("m_publishUid"), m_picVer), 1.0, 200, true)
                end
            end
            local sp = CCLoadSprite:call("createSprite", "daily-icon_kuang1.png")
            if sp then
                self.m_iconNode:addChild(sp)
            end
        end
    end
end
-------------------------------------------- AllianceDailyCell End --------------------------------------------

local numnow = 3
function AllianceDailyPublishView:create(uid)
	local view = AllianceDailyPublishView.new()
	if view:initView(uid or "") == false then
		return nil
	end
  	return view
end

function AllianceDailyPublishView:initView(uid)
    if self:init(true, 1) == false then
    	return false
	end
    self.m_locuuid = uid
	self:setHDPanelFlag(true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 9, true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 504, true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/AllianceDailyPublishView_lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("AllianceDailyPublishView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    self:addChild(nodeccb)

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    registerNodeEventHandler(self)
    
    if self.m_bIsPad then
        nodeccb:setScale(2.4)
        nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
        realSize = cc.size(realSize.width/2.4, realSize.height / 2.4)
    else
        local extH = self:getExtendHeight()
        nodeccb:setPositionY(extH)

        self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - extH)

        local size = self.m_infoList:getContentSize()
        self.m_infoList:setContentSize(cc.size(size.width, size.height + extH))
        for i = 1, 3 do
            local listNode = self["m_infoList"..i]
            local size = listNode:getContentSize()
            listNode:setContentSize(cc.size(size.width, size.height + extH))
        end
    end

    local bgBatch = CCCommonUtilsForLua:call("makeBatchBG", self.m_totalNode, realSize, ccp(0.5, 1), 1)

    CCCommonUtilsForLua:setButtonTitle(self.m_tabBtn1, getLang("134003"))
    CCCommonUtilsForLua:setButtonTitle(self.m_tabBtn2, getLang("134017"))
    CCCommonUtilsForLua:setButtonTitle(self.m_tabBtn3, getLang("134018"))

    -- local function onTouch(eventType, x, y)  
    --     if eventType == "began" then  
    --         return self:onTouchBegan(x, y)  
    --     elseif eventType == "moved" then  
    --         return self:onTouchMoved(x, y)  
    --     else
    --         return self:onTouchEnded(x, y)  
    --     end
    -- end
    -- self.m_touchlayer:setTouchEnabled(true)
    -- self.m_touchlayer:registerScriptTouchHandler(onTouch)
    -- self.m_touchlayer:setSwallowsTouches(true)

    -- AllianceDailyController.getInstance():getAllianceDailyInfo()
    self.m_viewType = 1
    self.m_tableView = {}
    return true
end

function AllianceDailyPublishView:onEnter()
    self.m_titleTxt:setString(getLang("134000")) --  联盟任务
    UIComponent:call("showPopupView", 1)
    -- registerScriptObserver(self, self.getDataBack, FavoriteListController.MSG_WORLD_FAVO_GET)  -- 获取数据更新
    -- registerScriptObserver(self, self.onUpdateDelItem, OndeItemSelectNotifyKey)   --点击选中删除数据通知

    local alliCtrl = AllianceDailyController:call("getInstance")
    alliCtrl:setProperty("isNumTip", false)
    self:showInterFaceCover(1)

    if self.m_locuuid ~= "" then
        alliCtrl:setProperty("m_locuuid", m_locuuid)
    else
        -- 自己的宝藏
        alliCtrl:call("startGetSendQuests")
    end
    -- 每日宝藏
    alliCtrl:call("startGetDailyQuests")

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
    self.m_dataMap = {}
    self:setData()
end

function AllianceDailyPublishView:onExit()
    -- unregisterScriptObserver(self, FavoriteListController.MSG_WORLD_FAVO_GET)
    -- unregisterScriptObserver(self, OndeItemSelectNotifyKey)  
    -- CCUserDefault:sharedUserDefault():setIntegerForKey("Favor_open_num", self.openIndex - 1);
    AllianceDailyController:call("getInstance"):setProperty("isNumTip", false)
    self:showInterFaceCover(0)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function AllianceDailyPublishView:onTouchBegan(x, y)
    return true
end

function AllianceDailyPublishView:onTouchMoved(x, y)

end

function AllianceDailyPublishView:onTouchEnded(x, y)

end

function AllianceDailyPublishView:showInterFaceCover(type)
    if type==1 then
        if self.m_waitInterface == nil then
            self.m_waitInterface = GameController:call("showWaitInterface1", self.m_putBtn)
            -- auto size = CCDirector::sharedDirector()->getWinSize();
            -- self.m_waitInterface->setPosition(ccp(size.width / 2, -size.height / 2));
        end
    elseif type==0 then
        if self.m_waitInterface ~= nil then
            self.m_waitInterface:call("remove")
            self.m_waitInterface = nil
        end
    end
end

function AllianceDailyPublishView:updateTime(dt)
    -- if self.m_viewType == 1 then
    --     self:updateMineQueueinfo()
    --     self:updateRefreshTime()
    -- end
end

function AllianceDailyPublishView:setData()
    for i = 1, 3 do
        local baseNode = self["m_subBg"..i]
        if i == self.m_viewType then
            baseNode:setVisible(true)
            self["m_tabBtn"..i]:setEnabled(false)
        else
            baseNode:setVisible(false)
            self["m_tabBtn"..i]:setEnabled(true)
        end
    end

    for i = 1, 3 do
        self:getMapData(i)
    end
    self:initDataView(self.m_viewType)
end

function AllianceDailyPublishView:getMapData(mapType)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")

    local allianceCtr = AllianceDailyController:call("getInstance")
    local dataMap = {}
    if mapType == 1 then
        -- 自己的宝藏
        self.m_subBgTxt1:setString(getLang("134048"))
        local gold = allianceCtr:call("getRefreshNeedGold")
        local m_refreshCount = allianceCtr:getProperty("m_refreshCount")
        if gold > 0 and m_refreshCount < 1 then
            if gold == 1111 then
                gold = 100
            end
            self.m_priceNode:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.m_downBtn1, "")
            self.m_priceLabel:setString(CC_ITOA(gold))
            self.m_inBtnLabel:setString(getLang("134022"))
        else
            CCCommonUtilsForLua:setButtonTitle(self.m_downBtn1, getLang("134022"))   -- 刷新任务
            self.m_priceNode:setVisible(false)
        end

        -- 设置数据
        local DailySendMapData = allianceCtr:getProperty("DailySendMapData")
        for key, DailySendMapDataId in pairs(DailySendMapData) do
            if DailySendMapDataId ~= "" then
                dataMap[#dataMap + 1] = DailySendMapDataId
            end
        end
        -- local NumInfact = #dataMap
        if #dataMap == 0 then
            numnow = 0
            self.m_noCellText:setVisible(true)
            self.m_noCellText:setString(getLang("134045")) -- 当前批次任务已经发布完，请刷新
        else
            self.m_noCellText:setVisible(false)
            self.m_noCellText:setString("")
            numnow = #dataMap
        end
        self.m_noCellBtn:setVisible(false)

        local m_sendCount = allianceCtr:getProperty("m_sendCount")
        if m_sendCount < 0 then
            m_sendCount = 0
        end

        self.m_timeTxt:setString(getLang("134077",m_sendCount))  
        self.m_freshtimelabel:setString(getLang("102164"))

        self.m_dataMap[1] = dataMap
    elseif mapType == 3 then
        -- 盟友的宝藏
        local DailyMapData = allianceCtr:getProperty("DailyMapData")
        local DailyMap = allianceCtr:getProperty("DailyMap")
    end
end

function AllianceDailyPublishView:changeTaskNum()
    self.m_mytasknum = AllianceDailyController:call("getMydailyTaskNum")
    
    if self.m_mytasknum == 0 then
        self.m_infogreen2:setVisible(false)
    else
        self.m_infogreen2:setVisible(true)
        self.m_tasknum2:setString(CC_ITOA(self.m_mytasknum))
    end
end

function AllianceDailyPublishView:changeHelpTaskNum()
    self.m_mytasknum = AllianceDailyController:call("getHelpRewardNum")
    
    if self.m_mytasknum == 0 then
        self.m_infogreen3:setVisible(false)
    else
        self.m_infogreen3:setVisible(true)
        self.m_tasknum3:setString(CC_ITOA(self.m_mytasknum))
    end
end

function AllianceDailyPublishView:initDataView(viewSize)
    local baseNode = self["m_infoList"..self.m_viewType]
    
    if self.m_tableView[self.m_viewType] then
        self.m_tableView[self.m_viewType]:resetListByNumChange(#self.m_dataMap[self.m_viewType])
    else
        local listViewSize = self["m_infoList"..self.m_viewType]:getContentSize()
        local function createFunc(index)
            local item = AllianceDailyCell.new()
            return item:create({
                itemData = self.m_dataMap[self.m_viewType][index + 1],
                viewType = self.m_viewType,
            })
        end

        local function refreshFunc(cell, index)
            cell:setData({
                itemData = self.m_dataMap[self.m_viewType][index + 1],
                viewType = self.m_viewType,
                })
        end

        self.m_tableView[self.m_viewType] = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.m_dataMap[self.m_viewType],
            cellSize    = AllianceDailyCellSize,
        })

        self["m_infoList"..self.m_viewType]:addChild(self.m_tableView[self.m_viewType])
    end
end

return AllianceDailyPublishView

