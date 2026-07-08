-- @Author:fenghaibin 
-- @Date: 2021-05-26
-- @Description: 金币献宝活动 主页面

local GoldenGiftView = class("GoldenGiftView", PopupBaseView)
local ShopMallController = require("game.shop.ShopMallController")
local DrawCycleAnim = Drequire("utils.drawCycleAnim")

function GoldenGiftView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenGiftView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onClickUp", "onClickAdd", "onBtnDraw", "onResetClick","onClickRate","onBtnOneKey"})
	self:initView()
end

function GoldenGiftView:initView()
    self.ui.m_bg1:setVisible(false)
    self.ui.m_bg2:setVisible(false)
    self.ui.m_baseNode:setVisible(false)
    self.ui.m_resetButton:setEnabled(false)
    self:getMgrIns():getEvent('refreshView'):add(self.refreshView,self)
    ShopMallController.getAfterBuyTicketEvent():add(self.updateDrawNodes,self)
    self.itemPosTbl = {
        {"0", "210"},{"70", "140"},{"140", "70"},
        {"210", "0"},{"140", "-70"},{"70", "-140"},
        {"0", "-210"},{"-70", "-140"},{"-140", "-70"},
        {"-210", "0"},{"-140", "70"},{"-70", "140"},
    }
    self:initStaticTxt()
    self:getMgrIns():reqData()
    -- self:initTicketPrice()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function GoldenGiftView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_costNum,"x1"},
		{self.ui.m_headDes,getLang('9461645') },
        {self.ui.m_drawOverTxt,getLang('9461664') },
        {self.ui.m_downDes1,getLang('9461661') },
        {self.ui.m_downDes2,getLang('9461662') },
        {self.ui.m_oneKeyTxt,getLang('9461732') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
		{self.ui.m_resetButton,"9461646"},  --9461646=重置
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

    local line = cc.LayerColor:create(cc.c4b(255, 255, 255, 255))
    local txtSize = self.ui.m_oneKeyTxt:getContentSize()
    lineWidth = txtSize.width + 4
    line:setContentSize(cc.size(lineWidth, 1))
    line:setAnchorPoint(cc.p(0, 1))
    line:setPosition(ccp(-lineWidth/2, -15))
    self.ui.m_oneKeyNode:addChild(line)
end

--特殊特效动画在这里添加
function GoldenGiftView:initAnimAndParNode( )
    local box_anim = utils.createSpine( 'GoldenGift_Up2_face' )
    if box_anim then
        self.ui.m_boxSpr:setVisible(false)
        box_anim:setAnimation(0, 'animation', true)
        self.ui.m_boxAnim:addChild(box_anim)
    end
end

function GoldenGiftView:showUpgradeAnimAndPar()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particle = ParticleController:call("createParticleForLua", plistPath.."baopanshengjitx_lizi.plist")
    if particle then 
        particle:setContentSize(cc.size(99999,99999))
        self.ui.m_parNode:addChild(particle)
    end

    local upgrade_anim = utils.createSpine( 'GoldenGift_Up1_face' )
    if upgrade_anim then
        upgrade_anim:setAnimation(0, 'animation', false)
        self.ui.m_upgradeAnim:removeAllChildren()
        self.ui.m_upgradeAnim:addChild(upgrade_anim)
    end
end

function GoldenGiftView:initTicketPrice()
    local ticketType = ShopMallController.getTicketType().GoldenGiftItem
    ShopMallController.showBuyTicketView(ticketType, function ( tbl )
        local param = ShopMallController.prepareParam(tbl)
        self.m_ticketPrice = param.singlePoint
    end)
end

function GoldenGiftView:refreshView()
    self.ui.m_baseNode:setVisible(true)
    DrawCycleAnim:tryClean()
    self:resetPlayState(false)
    self:updateDrawNodes()
    self:resetTicketIcon()

    local resetCount = self:getMgrIns():getCurDataMem('reset')
    self.ui.m_resetCount:setString(getLang('9461647', resetCount))  --9461647=剩余重置次数：{0}

    local exchangeId = self:getMgrIns():getCurDataMem('exchangeId')
    local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
    -- local exchangeData = {}
    local hadBuyLibao = table.isNilOrEmpty(exchangeData)
    self.ui.m_bg1:setVisible(not hadBuyLibao)
    self.ui.m_bg2:setVisible(hadBuyLibao)
    if not hadBuyLibao and not self.m_hadInitAnim then
        self.m_hadInitAnim = true
        self:initAnimAndParNode()
    end

    local allItemList = self:getMgrIns():getCurDataMem('itemArray')
    if not table.isNilOrEmpty(allItemList) then
        table.sort(allItemList, function(a,b)
            return atoi(a.index) < atoi(b.index)
        end)
    end
    if table.isNilOrEmpty(self.itemsDataTbl) then
        self.itemsDataTbl = {}
        self.ui.m_itemsRoot:removeAllChildren()
        for k,v in ipairs(self.itemPosTbl) do
            local _nodeItem = Drequire("game.activity.GoldenGift.GoldenGiftNode"):create(self:getMgrIns())
            _nodeItem:setPosition(v[1],v[2])
            _nodeItem:doSelected(false)
            _nodeItem:doLighting(false)
            _nodeItem:setCountLabel(0)
            local rwdTbl = self:getMgrIns():getRewards(allItemList[k].reward)
            _nodeItem:refreshCell(rwdTbl)
            self.ui.m_itemsRoot:addChild(_nodeItem)
            self.itemsDataTbl[k] = {rwdTbl, _nodeItem}
        end
    else
        -- need refresh reward
        -- rewards must sorted by index
        for k,v in ipairs(self.itemPosTbl) do
            local rwdTbl = self:getMgrIns():getRewards(allItemList[k].reward)
            self.itemsDataTbl[k][1] = rwdTbl
            local _nodeItem = self.itemsDataTbl[k][2]
            _nodeItem:refreshCell(rwdTbl)
        end

        self:updateItemNode()
    end
end

function GoldenGiftView:resetTicketIcon(  )
    if not self.m_hasSet then
        self.m_hasSet = true
        local r = {
            self.ui.m_juanSpr1,
            self.ui.m_juanSpr2,
        }
        local itemId = self:getMgrIns():getCurDataMem('itemId')
        for i,v in ipairs(r) do
            utils.resetItemIcon(v,itemId)
        end
    end
end

function GoldenGiftView:updateDrawNodes()
    self.ui.m_resetButton:setEnabled(true) --self:getMgrIns():checkCanReset()
    local allItemDraw = self:getMgrIns():checkAllDraw()
    self.ui.m_drawOverTxt:setVisible(allItemDraw)
    self.ui.m_oneKeyNode:setVisible(not allItemDraw)
    if allItemDraw then
        self.ui.m_drawButton:setEnabled(false)
    end

    local drawItem = self:getMgrIns():getCurDataMem('itemId')
    local _,info1 = utils.getItemNameByItemId(drawItem)
    local count = info1 and info1:call("getCNT") or 0
    self.ui.m_itemCount:setString(count)
    self.m_curCount = count
end

function GoldenGiftView:updateItemNode()
    local allItemList = self:getMgrIns():getCurDataMem('itemArray')
    for k,v in ipairs(self.itemsDataTbl) do
        local rwdTbl = self:getMgrIns():getRewards(allItemList[k].reward)
        v[2]:refreshCell(rwdTbl)
    end
end

function GoldenGiftView:onBtnDraw(pSender)
    if utils.delayClickBtn( pSender, 0.5 ) 
    or self.drawAniPlaying then
        return
    end
    self:drawReward(false)
end

function GoldenGiftView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenGift.GoldenGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenGiftView:onCleanup()
    DrawCycleAnim:tryClean()
    self:getMgrIns():getEvent('refreshView'):remove(self.refreshView,self)
    ShopMallController.getAfterBuyTicketEvent():remove(self.updateDrawNodes,self)
end

function GoldenGiftView:onEnter()
    registerScriptObserver(self, self.payFinished, GOLDEXCHANGE_LIST_CHANGE)
    local id = self:getMgrIns():getActId()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", id, "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "9461640"   --9461640=金币献宝
    end
    -- self.ui.m_titleTxt:setString(getLang(nameId))
    self:setTitleName(getLang(nameId))
    UIComponent:call("showPopupView", 4)

    self:updateTimer()
end

function GoldenGiftView:onExit()
    unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function GoldenGiftView:payFinished()
    self:getMgrIns():reqData()
end

function GoldenGiftView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461653")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function GoldenGiftView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function GoldenGiftView:onClickUp(pSender)
    if utils.delayClickBtn(pSender, 0.5) then
        return
    end
    local showAnim = function()
        self:runAction(utils.getDelayAction(0.5,function (  )
            self.ui.m_boxAnim:removeAllChildren()
            self.ui.m_boxSpr:setVisible(true)
            self:showUpgradeAnimAndPar()
        end))
    end
    local params = {
        generalItemTbl = self:getMgrIns().m_generalItemTbl,
        highItemTbl = self:getMgrIns().m_highItemTbl,
        callbackFun = showAnim,
    }
    local view = Drequire("game.activity.GoldenGift.GoldenGiftUpView"):create(params)
    PopupViewController:addPopupView(view)
end

function GoldenGiftView:onClickAdd(pSender)
    if utils.delayClickBtn(pSender, 0.5) then
        return
    end
    local ticketType = ShopMallController.getTicketType().GoldenGiftItem
    ShopMallController.showBuyTicketView(ticketType)
end

function GoldenGiftView:onResetClick(pSender)
    if utils.delayClickBtn(pSender, 0.5) then
        return
    end
    local resetCount = self:getMgrIns():getCurDataMem('reset')
    if atoi(resetCount) <= 0 then
        -- 622005=次数不足
        LuaController:flyHint("","",getLang("622005"))
        return 
    end
    local cb = function (  )
        self:getMgrIns():resetReward()
    end    
    local y_view = utils.getExtendClass("cusYesNoDialog",true).create(getLang("9461729"),
    getLang("9461730"),cb,{
        {order=2,title=getLang("9461731")},
        {order=1,title=getLang("9900241")}
    })
    y_view.ui.m_btnCancel:setVisible(false)
    y_view.ui.m_btnOK:setPositionX(0)
    PopupViewController:addPopupView(y_view)
end

function GoldenGiftView:resetPlayState(isPlaying)
    self.drawAniPlaying = isPlaying
    self.ui.m_drawButton:setEnabled(not isPlaying)
end

function GoldenGiftView:prepareData()
    self.rwdDataTbl = {}
    local allCanDrawData = {}
    local params = {}
    params.title = getLang('101553')
    params.rwdData = {}
    for k,v in ipairs(self.itemsDataTbl) do
        if not self:getMgrIns():isHadReceive(v[1].id) then
            local reward = self:getMgrIns():getRewards(v[1].id)
            if reward and reward.data then
                local r_data = reward.data[1]    -- 每个奖励只配了一个物品
                local info = self:getMgrIns():getItemInfoByRwdId(v[1].id)
                r_data.value.rate = info.rate
                table.insert(params.rwdData, r_data)
            end
        end
    end
    if not table.isNilOrEmpty(params.rwdData) then
        table.insert(self.rwdDataTbl, params)
    end
end

function GoldenGiftView:onClickRate()
    if self.drawAniPlaying then
        return
    end
    self:prepareData()
    if table.isNilOrEmpty(self.rwdDataTbl) then
        return
    end
    local viewClass = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView")
    local view = viewClass:create(self.rwdDataTbl)
    PopupViewController:addPopupView(view)
end

function GoldenGiftView:onBtnOneKey(pSender)
    if utils.delayClickBtn( pSender, 0.5 ) 
    or self.drawAniPlaying then
        return
    end
    self:drawReward(true)
end

function GoldenGiftView:drawReward( isAll )
    local allCanDrawNode = {}
    local allCanDrawData = {}
    for k,v in ipairs(self.itemsDataTbl) do
        if not self:getMgrIns():isHadReceive(v[1].id) then
            table.insert(allCanDrawData, v[1])
            table.insert(allCanDrawNode, v[2])
        end
    end
    if table.isNilOrEmpty(allCanDrawNode) then
        LuaController:flyHint("","",getLang("4249105"))
        return
    end

    if self.m_curCount < 1 or (isAll and self.m_curCount < #allCanDrawNode) then
        local ticketType = ShopMallController.getTicketType().GoldenGiftItem
        ShopMallController.showBuyTicketView(ticketType)
        return
    end

    self:updateItemNode()
    self:resetPlayState(true)
    local rwdData = {}
    local rwdInfo = ""
    if #allCanDrawNode == 1 then
        -- 不播放
        self:getMgrIns():reqDrawRwd( function(tbl)
            self:resetPlayState(false)
            local rewardId = tbl.rewardId 
            rwdData = tbl.rewardArray
            local oriRwdData = allCanDrawData[1]
            local oriNode = allCanDrawNode[1]
            if rewardId == oriRwdData.id then
                oriNode:doLighting(true)
                oriNode:doSelected(true)
                createTableFlyReward(rwdData)
            end
            self:updateDrawNodes()
        end, false)
    else
        -- 开始播放
        local drawResult = nil --{ math.random(1, #(allCanDrawNode)) }
        DrawCycleAnim:startAniOfDraw(allCanDrawNode,function ()
            return drawResult
        end, function (err)
            self:resetPlayState(false)
            if not err then
                -- createTableFlyReward(rwdData)
                local rwdArr = luaToArray(rwdData)
                PortActController:call("flyReward", rwdArr, true)
                CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
            else
                LuaController:flyHint("","",err)
                self:getMgrIns():reqData()
            end
        end)

        -- 请求奖励
        self:getMgrIns():reqDrawRwd( function(tbl)
            rwdData = tbl.rewardArray
            rwdInfo = tbl.rwdInfo
            drawResult = {}
            for _,rewardId in ipairs(tbl.rwdIdTbl) do
                local findItem,idx = table.find(allCanDrawData, function(cur)
                    return cur.id == rewardId
                end)
                if not table.isNilOrEmpty(findItem) then
                    table.insert(drawResult, tonumber(idx))
                end
            end
            self:updateDrawNodes()
        end, isAll)
    end
end

return GoldenGiftView
