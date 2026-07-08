-- @Author:fenghaibin 
-- @Date: 2021-03-03
-- @Description: 阵法狂欢特惠 主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local FormationBuyView = class("FormationBuyView", function() 
    return cc.Layer:create() 
end)

function FormationBuyView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"FormationBuyView.ccbi",0,viewSize,true,
    {'onShowDesBtn','onClickBtnBuy', 'onBtnCircleRight', 'onBtnCircleLeft'})
	self:initView() 
end

function FormationBuyView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.FormationBuy.FormationBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

function FormationBuyView:initView()
    self:initStaticTxt()
    self.libalListNodeSize = self.ui.m_libaoList:getContentSize()
    self.ui.m_btnBuy:setEnabled(false)
    self:initClickTime()
    self:initTableView()
    self:getMgrIns():getRefreshViewEvent():add(self.refreshView,self)
    self:getMgrIns():getUpdateViewEvent():add(self.updateView,self)
    self:getMgrIns():reqData()
end

function FormationBuyView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_headTxt,getLang('52122104') },    -- 52122104=立即获得
		{self.ui.m_midTxt,getLang('52122108') },     -- 52122108=购买后，完成任务解锁额外奖励
		{self.ui.m_bottomDes1,getLang('52122109') }, -- 52122109=本活动不参与任何其他充值活动
        {self.ui.m_taskDesTxt,getLang('52122110') }, -- 52122110=消耗阵法演练沙盘等行为获得积分
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function FormationBuyView:initClickTime( )
    local tomorrowtime = GlobalDataCtr.getTomorrowTime()
    cc.UserDefault:getInstance():setIntegerForKey(self:getMgrIns():getActMakeKey(), tomorrowtime)
end

function FormationBuyView:createParticle( )
    local tempNode = cc.Node:create()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/jiesuo_tuoweilizi.plist"
    local particle = ParticleController:call("createParticleForLua", plistPath)
    tempNode:addChild(particle)
    return tempNode
end

function FormationBuyView:updateView(data, cellIdx, rewardArr)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self:refreshCellList(data)
    local delayTime = self:getMgrIns():getIsBuyLibao() and 0 or 1
	self:runAction(utils.getDelayAction(delayTime,function (  )
        local moveNode = self:createParticle()
        local offset = self.ui.m_contentTable:getContentOffset()
        local posX = 70
        local posY = -((cellIdx - 1) * 150 + 675 - (offset.y - self.m_oriOffset.y))
        moveNode:setPosition(ccp(posX, posY))
        self.ui.m_particle:addChild(moveNode)
        local unlockNum = self:getMgrIns():getUnlockItemNum()
        local extraData = self.m_extraDataTbl[unlockNum]
        local tagetX = extraData.pos_x + 320
        local tagetY = -390
        extraData.data.isUnLocking = '1'
        local function callback()
            moveNode:removeFromParent()
            extraData.extraNode:showUnlockAnim(extraData.data, rewardArr)
        end
        local moveTo = cc.MoveTo:create(0.75, ccp(tagetX, tagetY))
        local func = cc.CallFunc:create(callback)
        moveNode:runAction(cc.Sequence:create(moveTo, func))
    end))
end

function FormationBuyView:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self:refreshCellList(data)
    self:refreshLibaoIcons(data)
    self:refreshExtraIcons(data)
end

function FormationBuyView:refreshCellList(data)
    local cellListData = data.gradeInfo
    table.sort(cellListData, function(a, b)
        return atoi(a.stageGrade) < atoi(b.stageGrade)
    end)
    local offset = self.ui.m_contentTable:getContentOffset()
	self:setTableViewDataSource("m_contentTable", cellListData)
	if not self.m_hadInit then
		self.m_hadInit = true
        self.m_oriOffset = self.ui.m_contentTable:getContentOffset()
	else
		self.ui.m_contentTable:setContentOffset(offset)
	end
end

function FormationBuyView:refreshExtraIcons(data)
    local otherRewardInfo = data.otherRewardInfo
    local rwdCount = #otherRewardInfo    
    local iconCellWidth = 90
    local startX = - (rwdCount - 1) * iconCellWidth / 2
    self.m_extraDataTbl = {}
    self.ui.m_extraRwdNode:removeAllChildren()
    for i = 1, rwdCount do
        local rwdData = otherRewardInfo[i]
        local posX = startX + (i - 1) * iconCellWidth
        local _node = self:getBuyNode(rwdData)
        _node:setPositionX(posX)
        self.ui.m_extraRwdNode:addChild(_node)
        local tmpExtraData = {
            data = rwdData,
            pos_x = posX,
            extraNode = _node
        }
        table.insert(self.m_extraDataTbl, tmpExtraData)
    end
end

function FormationBuyView:getBuyNode(rwdData)
    local _node = Drequire('game.WelfareIntegrate.FormationBuy.FormationBuyNode'):create(rwdData)
    return _node
end

function FormationBuyView:refreshLibaoIcons(data)
    local libaoId = data.giftId
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(libaoId)
    local isCanBuy = false
    if table.isNilOrEmpty(itemData) then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang('5600250') )
        self.ui.m_btnBuy:setEnabled(false)
    else
        isCanBuy = true
        self.exchangeData = itemData
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        local btnStr = data.isBuy == '1' and getLang('169108') or newPrice
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, btnStr)
        self.ui.m_btnBuy:setEnabled(data.isBuy == '0')
        -- 显示折扣比率
        self.ui.m_percentLabel:setString(itemData.percent.."%")
        local p_arr = string.splitNSep( itemData.item, "|;" )
        table.reverse(p_arr)
        local itemBlingNum = 0
        if itemData.para3 then 
            itemBlingNum = tonumber(itemData.para3) 
        end
        local itemsData = {}
        for k,v in ipairs(p_arr) do
            local isItemBling = false
            if itemBlingNum and k <= itemBlingNum then 
                isItemBling = true
            end
            local data = {
                type = v[3] or "7",
                value = {
                    id = v[1],
                    num = v[2] or "1"
                }
            }
            table.insert(itemsData,data)
        end
        self.scrollView = self:createLibaoIcons(itemsData, self.ui.m_libaoList, self.libalListNodeSize)
    end
    self.m_canBuyLibao = isCanBuy
end

function FormationBuyView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.FormationBuy.FormationBuyCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "FormationBuyCell")
end

function FormationBuyView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FormationBuyView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.refreshView,self)
    self:getMgrIns():getUpdateViewEvent():remove(self.updateView,self)
end

function FormationBuyView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
end

function FormationBuyView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function FormationBuyView:payFinished()
    self:getMgrIns():reqData()
end

function FormationBuyView:onShowDesBtn()
    local view = Drequire("game.WelfareIntegrate.FormationBuy.FormationBuyInfoView"):create(self.m_data.taskInfo)
    PopupViewController:addPopupView(view)
end

function FormationBuyView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("671104") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_endTimerLabel:setString(strTmp)
        else
            self.ui.m_endTimerLabel:setString(strTmp .. format_time(last))
        end
    end)
end

function FormationBuyView:createLibaoIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 75
	local iconCellWidth = 90
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6}, nil, {setKmg=true})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdIcons)
    
    local allChildren = rwdIcons:getContainer():getChildren()
    for _,v in ipairs(allChildren) do
        local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
        bg:setContentSize(cc.size(iconCellWidth, iconCellWidth / 4))
        bg:setScaleX(-1)
        bg:setAnchorPoint(ccp(1, 0))
        bg:setColor(cc.c3b(0,0,0))
        bg:setPosition(ccp(-iconCellWidth / 2 - 8, -iconCellWidth / 2 + 8))
        v.m_sprNode:addChild(bg)
        local plistPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
        local par1 = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi3.plist")
        par1:setContentSize(cc.size(99999, 99999))
	    v:addChild(par1)
    end
    return rwdIcons
end

function FormationBuyView:onBtnCircleRight( )
    if self.scrollView then
        local offset = self.scrollView:getContentOffset()
        local viewSize = self.scrollView:getViewSize()
        local contentSize = self.scrollView:getContentSize()
        local oneItemWidth = 90
        local afterOffset_x = oneItemWidth * (math.floor(offset.x/oneItemWidth) - 1)
        local maxOffsetW = viewSize.width - contentSize.width
        if afterOffset_x > maxOffsetW then
            self.scrollView:setContentOffset(cc.p(afterOffset_x, 0))
        else
            self.scrollView:setContentOffset(cc.p(maxOffsetW, 0))
        end
    end
end

function FormationBuyView:onBtnCircleLeft( )
    if self.scrollView then
        local offset = self.scrollView:getContentOffset()
        local contentSize = self.scrollView:getContentSize()
        local oneItemWidth = 90
        local afterOffset_x = oneItemWidth * (math.floor(offset.x/oneItemWidth) + 1)
        if afterOffset_x > 0 then
            self.scrollView:setContentOffset(cc.p(0, 0))
        else
            self.scrollView:setContentOffset(cc.p(afterOffset_x, 0))
        end
    end
end

function FormationBuyView:onClickBtnBuy( pSender, event )
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    if self.m_canBuyLibao and self.exchangeData then
		LiBaoController.getInstance():callPayment(self.exchangeData.id)
	end
end

return FormationBuyView