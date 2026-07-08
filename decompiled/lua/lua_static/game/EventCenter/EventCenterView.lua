--[[
    EventCenterView
    赛事中心主界面
]]

local EventCenterView = class("EventCenterView", PopupBaseView)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local EventCenterLibaoShowType = "288" -- 赛事中心礼包
local GiantDragonMgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()

function EventCenterView:create()
	local view = EventCenterView.new()
	Drequire("game.EventCenter.EventCenterView_ui"):create(view)
	if view:initView() then
		return view
    end
end

function EventCenterView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("doResourceByCommonIndex", 506, true)
    CCLoadSprite:call("doResourceByCommonIndex", 513, true)
    CCLoadSprite:call("loadDynamicResourceByName", "activity_res")
    self.ecCtrl = require("game.EventCenter.EventCenterController").getInstance()
    self:initCrossServerView()

    self.tabItemList = LiBaoController.getInstance():getExchangeListByShowType(EventCenterLibaoShowType)
    self.canGetEventLibao = true
    -- 赛事中心礼包获取不到时，显示促销礼包
    if self.tabItemList == nil or #self.tabItemList == 0 then
        self.canGetEventLibao = false
        local tabList = ModifyLibaoMgrInst:getTabShowTypeBySort()
        if tabList then
            self.tabItemList = tabList[1]
        end
    else
        self.tabItemList =  require("game.LiBao.ModifyLibaoMgrV1").getInstance():_mergeGroupData(self.tabItemList)
    end
    self:initTableView()

    self:addButtonPaticle()

    if CCCommonUtilsForLua:isFunOpenByKey("match_free_act") then 
        self.ui.m_nodeCenterRw:setVisible(true)
        self:updateRewardBoxView()
    end

    if GiantDragonMgrIns:isCanOpenView() then
        local sprName = GiantDragonMgrIns:checkHightLetter() and 'GiantDragon_LetterIconH.png' or 'GiantDragon_LetterIconL.png'
        if GiantDragonMgrIns:checkHadAcceptTask() then
            sprName = 'GiantDragon_enterIcon.png'
        end
        local picFrame = utils.getSafeSpriteFrame( sprName, "blankFrame.png" )
        if picFrame then
            self.ui.m_openActSpr:setSpriteFrame(picFrame)
        end
        self.ui.m_openActNode:setVisible(true)
        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                self.ui.m_openActNode:addChild(particle)
            end
        end
    end

    return true
end

function EventCenterView:initCrossServerView()
    CCLoadSprite:call("loadDynamicResourceByName", "bank_new")

    local parent = self.ui.m_desScroll:getParent()
    local x, y = self.ui.m_desScroll:getPosition()
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_desScroll:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(x, y))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setBounceable(true)
    scrollView:setClippingToBounds(true)
    scrollView:setDelegate()
    parent:addChild(scrollView)

    self.centerDataArr = {}
    local config = CCCommonUtilsForLua:getGroupByKey("contest_center")

    for _, configData in pairs(config) do
        -- if configData.if_show == "1" then
            self:getDataByIdNew(configData)
        -- end
    end

    local csbManager = require("game.crossThrone.CrossServerBattleManager")

    table.sort(self.centerDataArr, function ( data1, data2 )
        if data1.isOpen == data2.isOpen then
            local fight1 = csbManager:isInFight(data1.actId)
            local fight2 = csbManager:isInFight(data2.actId)
                
            if fight1 == true and fight2 == false then
                return false
            elseif fight1 == false and fight2 == true then
                return true
            elseif data1.state ~= data2.state then
                return data1.state > data2.state
            else
                local order1 = tonumber(data1.configData.order) or 1
                local order2 = tonumber(data2.configData.order) or 1
                return order1 < order2
            end
        else
            return data1.isOpen < data2.isOpen
        end
    end)

    for i,v in ipairs(self.centerDataArr) do
        local cell = Drequire("game.EventCenter.EventCenterCell"):create(v)
        cell:setPosition(ccp(0, (i-1)*200))
        scrollView:addChild(cell)
    end

    local totalHeight = #self.centerDataArr * 200
    scrollView:setContentSize(CCSize(viewSize.width, totalHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - totalHeight))
    self.m_scrollView = scrollView
end

function EventCenterView:initTableView()
    local pageNode = cc.Node:create()
    self.ui.m_infoList:addChild(pageNode, 1)
    self.viewSize = self.ui.m_infoList:getContentSize()
    pageNode:setPosition(cc.p(self.viewSize.width*0.5, 10))
    self.m_pageNode = pageNode

    local tbl = self.tabItemList or {}
    local num = #tbl
    if num == 0 then
        num = 1
    end
    self:showPageNode(num)

    if self.m_tableView then
        self.m_tableView:resetListByNumChange(#self.tabItemList)
        self.m_tableView:setVisible(true)
    else
        local listViewSize = self.viewSize
        local view = Drequire("game.EventCenter.EventCenterLibaoCell")

        local tbl = self.tabItemList
        local pageOrder = 0

        local function createFunc(index)
            self:getCreateCellEvent():emit(view,"cls")
            local ret = view.new():create({
                    showType = 1,
                    viewSize = listViewSize, 
                    itemData = self.tabItemList[index+1],
                    index = index
                    },self)

            self:getCreateCellEvent():emit(ret)
            return ret
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.tabItemList[index+1],
                index = index
                })

            self:getCreateCellEvent():emit(cell,"refresh")
        end

        local function cellMoveEvent(cell, index)
            self.curMoveIndex = index
            self.currentCell = cell
            self.touchMoveBtnIndex = nil
            if self.m_pageflag and self.m_pageNode and self.m_pageNode:getChildByTag(index+1) then
                self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(index+1):getPositionX())
            end
        end

        local function cellTouchedEvent(cell, index)
            if self.canGetEventLibao then
                local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500004")
                PopupViewController:call("addPopupView", view)  
            else
                local view = Drequire("game.LiBao.LibaoTabGroupView_New"):create()
                PopupViewController:addPopupInView(view)    
            end     
        end

        self.m_tableView = Drequire("game.utility.TableViewCircle").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellMoveEvent = cellMoveEvent,
            cellTouchedEvent = cellTouchedEvent,
            cellNum     = #(self.tabItemList or {}),
            numFunc = function()
                -- if self.tabItemList and #self.tabItemList then
                -- else
                --     self:onClickBtn(3, self.groupList[1])
                -- end
                return self.tabItemList and #self.tabItemList or 0
            end,
            cellSize    = self.viewSize,
        })

        self.ui.m_infoList:addChild(self.m_tableView)
        if pageOrder and pageOrder > 0 and pageOrder < #self.tabItemList then
            self.m_tableView:moveNextCell(pageOrder, true)
        end
    end
    self.m_tableView:setPosition(cc.p(0, 0))
    
    if self.curMoveIndex then
        self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(self.curMoveIndex+1):getPositionX())
    else
        self.m_pageflag:setPositionX(0)
    end
end

function EventCenterView:showPageNode(num)
    local offsetX = 30
    local startX = 0 - (num-1)*0.5*offsetX
    self.m_pageNode:removeAllChildren()
    local dark,bright = self:getDotResPng()
    for i = 1, num do
        local spr = CCLoadSprite:call("createSprite", dark)
        self.m_pageNode:addChild(spr)
        spr:setPositionX(startX + offsetX*(i-1))
        spr:setTag(i)
    end
    local spr = CCLoadSprite:call("createSprite", bright)
    self.m_pageNode:addChild(spr)
    self.m_pageflag = spr
end

function EventCenterView:getDotResPng(  )
    return "Gold_02_gold_new.png" , "Gold_01_gold_new.png"
end

function EventCenterView:getCreateCellEvent()
    local createCellEv = self.m_createCellEv
    if not createCellEv then
        createCellEv = utils.getEventClass():create()
        self.m_createCellEv = createCellEv
    end
    return createCellEv
end

function EventCenterView:getDataByIdNew( configData )
    local actId = configData.activity_id
    local obj = ActivityController:call("getActObj", actId)
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    local endTime=0;
    local state=-1;
    local tbl= {}
    if nil ~= obj and CCCommonUtilsForLua:isFunOpenByKey(configData.fun_on) then
        local stageObj = obj:call("getCurActivityStageAndLeftTime")
        local case_cond = 99
        if stageObj and stageObj.curStage then
            case_cond = stageObj.curStage
        end

        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        if nowtime >= sT  and nowtime < eT then
            endTime=eT
        elseif nowtime < sT then
            endTime=sT
        else
            endTime=0
        end

        tbl.actId = actId
        tbl.state = case_cond
        tbl.endTime = endTime
        tbl.configData = configData

        table.insert(self.centerDataArr, tbl)

        if obj.requestActivityDetail then
            obj:requestActivityDetail()
        else
            obj:call("requestActivityDetail")
        end
        tbl.isOpen = 1 -- 是否开启
    elseif nil == obj then
    else
        tbl.isOpen = 0
        tbl.actId = actId
        tbl.state = -1
        tbl.endTime = endTime
        tbl.configData = configData
        table.insert(self.centerDataArr, tbl)
    end

end

function EventCenterView:onEnter()
    self:setTitleName(getLang("168620")) -- 168620=赛事中心
    registerScriptObserver(self, self.updateRewardBoxView, "MsgUpdateEventCenterRewardStatus")
end

function EventCenterView:onExit()
    unregisterScriptObserver(self, "MsgUpdateEventCenterRewardStatus")
end

function EventCenterView:onClickGloryButton()
    -- 打开荣耀殿堂界面
    local view = Drequire("game.EventCenter.EventCenterGloryView"):create()
    PopupViewController:addPopupInView(view)
end

function EventCenterView:addButtonPaticle()
    local particleNode = cc.Node:create()
    local PaticleEff = ParticleController:call("createParticle", "Upgradegift4_0")--1 紫色 2 蓝色 3金色 4 小
    PaticleEff:setPosition(cc.p(320,104))
    self.ui.m_gloryBtn:addChild(PaticleEff)
    local PaticleEff2 = ParticleController:call("createParticle", "Upgradegift4_1")
    PaticleEff2:setPosition(cc.p(320,104))
    particleNode:addChild(PaticleEff2)
    self.ui.m_gloryBtn:addChild(particleNode)
end

function EventCenterView:onClickGetReward()
    if self.ecCtrl.canGetDailyRw == 1 then
        self.ecCtrl:reqDailyBoxReward()
    end
end

function EventCenterView:updateRewardBoxView()
    self.ui.m_nodeBoxAni:removeAllChildren()
    if self.ecCtrl.canGetDailyRw == 1 then
        local par1 = ParticleController:call("createParticle", string.format("RaisingStars_%d", 2))
        par1:setPositionY(10)
        par1:setScale(1.5);
        self.ui.m_nodeBoxAni:addChild(par1,2)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprRwBox, false)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprRwBox, true)
    end
end

function EventCenterView:onOpenAct()
    LogController:sendBiEvent("GiantDragonAct_ClickEnvelope", {type = 3})
    PopupViewController:call('removePopupView', self)
    GiantDragonMgrIns:showView()
end

return EventCenterView