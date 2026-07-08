-- @Author:fenghaibin 
-- @Date: 2020-08-18
-- @Description: 超级福利主页面

local SuperBenefitsView = class("SuperBenefitsView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DrawCycleAnim = Drequire("utils.drawCycleAnim")

function SuperBenefitsView:create()
    local view = SuperBenefitsView.new()

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.SuperBenefits.SuperBenefitsView_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,0,winSize,66,"m_RootNode")
   
    -- utils.getExtendClass( "Template_ui" ):create(view,"SuperBenefitsView.ccbi",0,nil,true,
    -- {"onClickBtnFaq","onBtnDraw",'onClickBtnInfo'})
    if view:initView() then
        return view
    end
end

function SuperBenefitsView:initView()
    self.ui.m_drawInfoTxt:setString(getLang("9461430"))
    self.ui.m_btnDrawTxt:setString(getLang("9461434"))
    self.itemPosTbl = {
        {"0", "110"},{"150", "110"},{"150", "0"},{"150", "-110"},
        {"0", "-110"},{"-150", "-110"},{"-150", "0"},{"-150", "110"},
    }
    self:initTableView()

    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

-- 更新界面
function SuperBenefitsView:updateView( )
    DrawCycleAnim:tryClean()
    self.drawAniPlaying = false
    self:updateDrawCount()
    if table.isNilOrEmpty(self.itemsDataTbl) then
        self.itemsDataTbl = {}
        self.ui.m_itemsRoot:removeAllChildren()
        local allRewardList = self:getMgrIns().m_allRewardList
        for k,v in ipairs(self.itemPosTbl) do
            local _nodeItem = Drequire("game.activity.SuperBenefits.SuperBenefitsNode"):create(self:getMgrIns())
            _nodeItem:setPosition(v[1],v[2])
            _nodeItem:setCountLabel(0)
            _nodeItem:doSelected(false)
            _nodeItem:doLighting(false)
            local rwdTbl = self:getMgrIns():getRewards(allRewardList[k])
            _nodeItem:refreshCell(rwdTbl)
            self.ui.m_itemsRoot:addChild(_nodeItem)
            self.itemsDataTbl[k] = {rwdTbl, _nodeItem}
        end
    else
        self:updateItemNode()
    end
    local allLibaoList = self:getMgrIns():getAllLibaoList()
    self.ui.m_allBuyLabel:setVisible(false)
	if table.isNilOrEmpty(allLibaoList) then
		self.ui.m_allBuyLabel:setString(getLang("9461440"))	--9461440=今日礼包已购买完
		self.ui.m_allBuyLabel:setVisible(true)
		self.ui.m_contentTable:setVisible(false)
    else
        table.sort(allLibaoList, function(a, b) 
            local newPopupA = LiBaoController.getInstance():getNewPopupValue(a)
            local newPopupB = LiBaoController.getInstance():getNewPopupValue(b)
            if newPopupA == newPopupB then
                return tonumber(a.id) > tonumber(b.id)
            end
            return newPopupA > newPopupB
        end)
        self:setTableViewDataSource("m_contentTable", allLibaoList)
    end
end

function SuperBenefitsView:reloadTableView()
    local offset = self.ui.m_contentTable:getContentOffset()
    self.ui.m_contentTable:reloadData()
    self.ui.m_contentTable:setContentOffset(offset)
end

function SuperBenefitsView:updateDrawCount()
    self.m_data = self:getMgrIns().m_curData
    if table.isNilOrEmpty(self.m_data ) then
        return
    end
    self.m_drawCount = self.m_data.num
    self.ui.m_countDrawNum:setString(getLang("9461432",self.m_drawCount))
end

function SuperBenefitsView:updateItemNode()
    local allRewardList = self:getMgrIns().m_allRewardList
    for k,v in ipairs(self.itemsDataTbl) do
        local rwdTbl = self:getMgrIns():getRewards(allRewardList[k])
        v[2]:refreshCell(rwdTbl)
    end
end

function SuperBenefitsView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.SuperBenefits.SuperBenefitsCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		2, "SuperBenefitsCell")
end

function SuperBenefitsView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function SuperBenefitsView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
end

function SuperBenefitsView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_labelTitle:setString(getLang("9461429"))
    self:updateTimer()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.reloadTableView, GOLDEXCHANGE_SHOW_REFRESH)
end

function SuperBenefitsView:onExit()
    DrawCycleAnim:tryClean()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_REFRESH)
end

function SuperBenefitsView:payFinished()
    self:getMgrIns():reqData()
end

function SuperBenefitsView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SuperBenefits.SuperBenefitsMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SuperBenefitsView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461445")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SuperBenefitsView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("9461431") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_endTimerLabel:setString(strTmp)
        else

            self.ui.m_endTimerLabel:setString(strTmp .. getLang("105805", format_time(last)))
        end
    end)
end

function SuperBenefitsView:onBtnDraw(pSender)
    if utils.delayClickBtn( pSender, 0.5, true ) or self.drawAniPlaying then
        return
    end
    if atoi(self.m_drawCount) < 1 then
        LuaController:flyHint("","",getLang("9900098"))
        return
    end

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
    self:updateItemNode()
    self.drawAniPlaying = true
    local rwdData = {}
    if #allCanDrawNode == 1 then
        -- 不播放
        self:getMgrIns():reqDrawRwd( function(tbl)
            self.drawAniPlaying = false
            local rewardId = tbl.rewardId 
            rwdData = tbl.rewardArray
            local oriRwdData = allCanDrawData[1]
            local oriNode = allCanDrawNode[1]
            if rewardId == oriRwdData.id then
                oriNode:doLighting(true)
                oriNode:doSelected(true)
                local function callBack()
                    createTableFlyReward(rwdData)
                end
                local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(rwdData, getLang("9200137"))
                if view then
                    view:setCalllBack(callBack)
                    PopupViewController:addPopupView(view)
                else
                    callBack()
                end
            end
            self:updateDrawCount()
        end)
    else
        -- 开始播放
        local drawResult = nil --{ math.random(1, #(allCanDrawNode)) }
        DrawCycleAnim:startAniOfDraw(allCanDrawNode,function ()
            return drawResult
        end, function (err)
            self.drawAniPlaying = false
            if not err then
                local function callBack()
                    createTableFlyReward(rwdData)
                end
                local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(rwdData, getLang("9200137"))
                if view then
                    view:setCalllBack(callBack)
                    PopupViewController:addPopupView(view)
                else
                    callBack()
                end
            end
        end)

        -- 请求奖励
        self:getMgrIns():reqDrawRwd( function(tbl)
            local rewardId = tbl.rewardId 
            rwdData = tbl.rewardArray
            local findItem,idx = table.find(allCanDrawData, function(cur)
                return cur.id == rewardId
            end)
            if findItem then
                drawResult = {}
                table.insert(drawResult, tonumber(idx))
            end
            self:updateDrawCount()
        end)
    end
end

function SuperBenefitsView:prepareData()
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
                local pw = self:getMgrIns():getRewardPower(v[1].id)
                r_data.value.rate = pw
                table.insertWithSort(params.rwdData, r_data, function(a,b)
                    return atoi(a.value.rate) < atoi(b.value.rate)
                end)
            end
        end
    end
    if not table.isNilOrEmpty(params.rwdData) then
        table.insert(self.rwdDataTbl, params)
    end
end

function SuperBenefitsView:onClickBtnInfo()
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

return SuperBenefitsView