

local RechargeLegendView = class("RechargeLegendView", PopupBaseView, utils.getAutoManageClass())
RechargeLegendView.__index =  RechargeLegendView

function RechargeLegendView:create(actId)
 local view = RechargeLegendView.new()

    local winSize =  GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.RechargeLegend.RechargeLegendView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,4,winSize,66,"m_rootNode")
   -- Drequire("game.RechargeLegend.RechargeLegendView_ui"):create(view, 4)
    if view:initView(actId) then
        return view
    end
    return false
end

function RechargeLegendView:initView(actId)
    self.actId = actId
	dump("RechargeLegendView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "57224_face")
    -- self:setTitleName(RechargeLegendController:getTitle())
    self.ui.m_pLabelTotalGold:setString(RechargeLegendController:getTotalGoldLabelStr())
    self.ui.m_pLabelTotalPeople:setString(RechargeLegendController:getTotalPeopleLabelStr())
    self.ui.m_pLabelActDes:setString(RechargeLegendController:getActDesLabelStr())
	self.ui.m_pNodeIcon:removeAllChildren()
    self.ui.m_rankBtn:setVisible(CCCommonUtilsForLua:isFunOpenByKey("alliance_recharge_rank"))

    -- 粒子
    self.ui.m_parNode:removeAllChildren()
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_recharge_rank") then
        local particles={bottom={"richangfulibaoxiang3fx1", "richangfulibaoxiang3fx2"}, top={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}}
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"
        for k,v in pairs(particles) do
            if k == "top" then 
                for kb, vb in pairs(v) do
                    local particle = ParticleController:call("createParticleForLua", rootPath..vb..".plist")
                    if particle then 
                        self.ui.m_parNode:addChild(particle)
                    end
                end
            end 
        end
    end

    --活动图
    local spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")

    local icon = CCLoadSprite:call("getSF", "57224_ad1_new.png")
    if icon ~= nil then 
        spr = CCLoadSprite:call("createSprite","57224_ad1_new.png")
    else
        dump("error:recharge legend bg icon is not found+++")
    end
    self.ui.m_pNodeIcon:addChild(spr)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecharge, getLang("111910"))
 
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    -- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    -- self:update(0)
    self:updateTimeLeft()
    
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    utils.attachBackFrom(self, self.actId or "57224")
    return true
end

-- function RechargeLegendView:update(dt)
--     self:updateTimeLeft()
-- end

function RechargeLegendView:updateTimeLeft(  )
    local obj = ActivityController:call("getInstance"):call("getActObj", "57224")
    if obj then
        local endTime = obj:getProperty("endTime")
        local timeComp = self.m_cdComp
        if not timeComp then
            timeComp = utils.attachCDForLabel(self.ui.m_timeOverLabel,endTime)
            self:autoManageNode(timeComp)
            self.m_cdComp = timeComp
            -- :setString(obj:call("getGameTickStr"))
        else
            timeComp:reset(endTime)
        end
    end
end

function RechargeLegendView:onPayDataBack()
    RechargeLegendController:pullRechargeLegendViewData()
end

function RechargeLegendView:onEnter()
    -- dump("RechargeLegendView:onEnter+++") 
    UIComponent:call("showPopupView", 4)
    self:setTitleName(RechargeLegendController:getTitle())
    registerScriptObserver(self, self.onAllianceRechargeGetDataBack, AllianceRechargeGetDataBack)
    registerScriptObserver(self, self.updateView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.onPayDataBack, PAYMENT_COMMAND_RETURN)
    RechargeLegendController:pullRechargeLegendViewData(self.actId)
end

function RechargeLegendView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, AllianceRechargeGetDataBack)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function RechargeLegendView:onTouchBegan(x, y)
    return true
end

function RechargeLegendView:onTouchMoved(x, y)
end

function RechargeLegendView:onTouchEnded(x, y)
end

function RechargeLegendView:onAllianceRechargeGetDataBack()
    self:updateView()
end

function RechargeLegendView:updateView()
    self.ui.m_pLabelTotalGold:setString(RechargeLegendController:getTotalGoldLabelStr())
    self.ui.m_pLabelTotalPeople:setString(RechargeLegendController:getTotalPeopleLabelStr())
    self.ui.m_pNodeGoldTable:removeAllChildren()
    self.ui.m_pNodeManTable:removeAllChildren()

    if CCCommonUtilsForLua:isFunOpenByKey("alliance_recharge_newui") then -- 联盟累充 新界面
        -- 检查奖励信息是否存在
        self.m_alliance_recharge = RechargeLegendController:getRewardIds()
        if not RechargeLegendController:checkIsGetReward() then
            return
        end
        self.ui.node_new:setVisible(true)
        self.ui.node_bottom:setVisible(false)
        self.ui.node_old:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.btn_Charge, getLang("111910"))

        local allData = RechargeLegendController:getAllData()
        local totalPeople = tonumber(allData.totalPeople)
        local totalRecharge = tonumber(allData.totalRecharge)
        local function _touchFunc(beShow, itemData, x, y)
            if beShow then
                self.descNode:setVisible(true)

                local itemId = itemData.value.id
                local name = CCCommonUtilsForLua:getPropById(itemId, "name")
                local content = CCCommonUtilsForLua:getPropById(itemId, "description")
                self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
                local contentSize = self.descNode:getContentSize()
                self.descNode:setPositionY(y + contentSize.height*0.5)
                if CCCommonUtilsForLua:isIosAndroidPad() then
                    self.descNode:setPositionY(y / 2.4 + contentSize.height*0.5)
                end
            else
                self.descNode:setVisible(false)
            end
        end

        self.m_tableDatabottom = {}
        local goldData = RechargeLegendController:getGoldTableViewData()
        local manData = RechargeLegendController:getManTableViewData()
        if goldData and manData then
            function sortByIdAndIsGet(a,b)
                -- return tonumber(a.level) < tonumber(b.level)
                if tonumber(a.state) == tonumber(b.state) then
                    if tonumber(a.bottom) < tonumber(b.bottom) then
                        return true
                    else
                        return false
                    end
                elseif tonumber(a.state) < tonumber(b.state) then
                    return false
                elseif tonumber(a.state) > tonumber(b.state) then
                    return true
                end
            end

            for i,v in ipairs(goldData) do
                if v.state and v.state == "0" then
                    v.state = "1.5"
                end
            end
            table.sort( goldData, sortByIdAndIsGet )

            for i,v in ipairs(manData) do
                if v.state and v.state == "0" then
                    v.state = "1.5"
                end
            end

            table.sort( manData, sortByIdAndIsGet )

            local rewardData = RechargeLegendController:getRewardData()
            -- 标题1
            local tempTbl = {}
            tempTbl.type = 1
            tempTbl.costPoint = totalRecharge
            table.insert(self.m_tableDatabottom , tempTbl)

            for i,v in ipairs(goldData) do
                local tempTbl = {}
                tempTbl.type = 2
                tempTbl.rewardMax = tonumber(v.target)
                tempTbl.costPoint = totalRecharge
                tempTbl.state = v.state
                tempTbl.costReward = rewardData[v.reward]
                table.insert(self.m_tableDatabottom , tempTbl)

                tempTbl.touchFunc = _touchFunc
                tempTbl.parent = self.ui.m_rewardListNode
            end
            -- 标题2
            local tempTbl = {}
            tempTbl.type = 3
            tempTbl.costPoint = totalPeople
            table.insert(self.m_tableDatabottom , tempTbl)

            for i,v in ipairs(manData) do
                local tempTbl = {}
                tempTbl.type = 4
                tempTbl.rewardMax = tonumber(v.target)
                tempTbl.costPoint = totalPeople
                tempTbl.state = v.state
                tempTbl.costReward = rewardData[v.reward]
                table.insert(self.m_tableDatabottom , tempTbl)

                tempTbl.touchFunc = _touchFunc
                tempTbl.parent = self.ui.m_rewardListNode
            end
        end
        -- 下方列表
        self.ui:setTableViewDataSource("m_rewardListNode", self.m_tableDatabottom)
    else
        self.ui.node_bottom:setVisible(true)
        self.ui.node_old:setVisible(true)
        self.ui.node_new:setVisible(false)
        local data = RechargeLegendController:getGoldTableViewData()
        dump(data,"data1+++")
        local view = Drequire("game.RechargeLegend.RechareLegendProView").create(data, Recharge_Legend_Total_Recharge)
        if view then
            self.ui.m_pNodeGoldTable:addChild(view)
        end
        
        data = RechargeLegendController:getManTableViewData()
        dump(data,"data2+++")
        view = Drequire("game.RechargeLegend.RechareLegendProView").create(data, Recharge_Legend_Total_People)
        if view then
            self.ui.m_pNodeManTable:addChild(view)
        end
    end

end

function RechargeLegendView:onHelpBtnClick()
    CCCommonUtilsForLua:call("flyText", RechargeLegendController:getActDetailDesLabelStr())
end

--前往充值
function RechargeLegendView:onRechargeClicked()
	local path = "game.LiBao.LibaoCommonPopupView"
    local view = Drequire(path):create()
    PopupViewController:addPopupView(view)
end

function RechargeLegendView:onClickChargeBtn()
    self:onRechargeClicked()
end

function RechargeLegendView:onClickRankBtn()
    local view = Drequire("game.RechargeLegend.RechargeLegendRankView").create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function RechargeLegendView:cellSizeForTable(tab, idx)
    local cellType = self.m_tableDatabottom[idx + 1].type
    if tonumber(cellType) == 1 or tonumber(cellType) == 3 then
        return 640, 65
    else
        return 640, 140
    end
end


return RechargeLegendView



