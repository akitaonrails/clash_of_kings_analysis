-- @Author:fenghaibin 
-- @Date: 2020-11-05
-- @Description: 幸运抽奖主页面

local LuckyDrawSkinView = class("LuckyDrawSkinView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local MAXSHOWNUM = 5
local CELL_SIZE = 230
local MOVE_TIME = 0.5
function LuckyDrawSkinView:create()
    local view = LuckyDrawSkinView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyDrawSkinView.ccbi",0,nil,true,
    {"onClickBtnFaq","onGotoClick",'onBtnLuckyKey','onBtnResult','onGoPrev','onGoNext'})
    if view:initView() then
        return view
    end
end

function LuckyDrawSkinView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.LuckyDrawSkin.LuckyDrawSkinMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function LuckyDrawSkinView:initView()
    self.ui.m_desTxt:setString(getLang('9461509'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang('9461511'))
    self.ui.m_notRefeshTxt:setString(getLang('9461478'))
    self.ui.m_resultBtnTxt:setString(getLang('9461512'))
    local cSize = self.ui.m_resultBtnTxt:getContentSize()
    local lineSpr =  CCLoadSprite:call("createScale9Sprite","DEC_fengexian02.png")
    lineSpr:setColor(cc.c3b(236,220,170))
    lineSpr:setContentSize(cc.size(cSize.width, 4))
	lineSpr:setPosition(cc.p(0,-15))
	lineSpr:setOpacity(225)
	self.ui.m_resultNode:addChild(lineSpr)
	local sf = CCLoadSprite:call("getSF", 'LuckyDrawSkin_bg2.png')
	if sf then
		self.ui.m_bgSpr:setSpriteFrame(sf)
	end
	self.ui.m_goPrev:setVisible(false)
	self.ui.m_goNext:setVisible(false)
	self.ui.m_noticeNode:setVisible(false)
	self.ui.m_bottomNode:setVisible(false)
	self.m_isFirstTime = self:getMgrIns():getIsFirstTimeInView()
	-- self.m_isFirstTime = true
	if self.m_isFirstTime then
		self.ui.m_startTxt1:setString(getLang('9461500'))	--9461500=幸运抽奖
		self.ui.m_startTxt3:setString(getLang('9461500'))
		self.ui.m_startTxt2:setString(getLang('9461587'))	--9461587=本次的大奖是
		self.ui.m_startTxt2:enableShadow(cc.c4b(255,255,255), cc.size(0,-2), 2)
	end

	self.ui.m_startNode:setVisible(self.m_isFirstTime)
	self.ui.m_startBtn:setVisible(self.m_isFirstTime)

	self:initKeyNodes()
	self:initClickTime( )
	self:initTableView()
	self:initAnimAndParNode()
	self.ui.m_animNode:setVisible(not self.m_isFirstTime)
	self.m_selectEvent = utils.getEventClass():new()
    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function LuckyDrawSkinView:initKeyNodes()
	self.ui.m_luckyKeyNode:removeAllChildren()
	self.m_keyNodeTbl = {}
	local startX = -236
	local startY = -13
	local cWidth = 118
	local rHeight = 55
	for row = 1, 2 do
		for col = 1, 5 do
			local keyNode = Drequire('game.activity.LuckyDrawSkin.LuckyDrawSkinNode'):create()
			local tmpX = startX + (col - 1) * cWidth
			local tmpY = startY - (row - 1) * rHeight
			keyNode:setPosition(tmpX, tmpY)
			self.ui.m_luckyKeyNode:addChild(keyNode)
			table.insert(self.m_keyNodeTbl, keyNode)
		end
	end
end

function LuckyDrawSkinView:initClickTime( )
	local nextTime = self:getMgrIns():getActivityEndAt()
	-- local nextTime = getTimeStamp() + 60
    cc.UserDefault:getInstance():setIntegerForKey("LuckyDrawSkinFirstInMarkTime", nextTime)
end

--特殊特效动画在这里添加
function LuckyDrawSkinView:initAnimAndParNode()
	local animaObj = utils.createSpine( 'LuckyDrawSkin_face', 'animation' )
	if animaObj then
		self.ui.m_animNode:removeAllChildren()
		self.ui.m_animNode:addChild(animaObj)
		self.m_animaObj = animaObj
	end
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
	local particle = ParticleController:call("createParticleForLua", plistPath.."daguang_liangdian.plist")
    if particle then 
		particle:setContentSize(cc.size(99999,99999))
		particle:setPositionY(50)
        self.ui.m_animNode:addChild(particle)
    end
end

function LuckyDrawSkinView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.LuckyDrawSkin.LuckyDrawSkinCell", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
		3, "LuckyDrawSkinCell")
end

function LuckyDrawSkinView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LuckyDrawSkinView:tableCellTouched(tab, cell)
end

function LuckyDrawSkinView:scrollViewDidScroll(tab)
	if self.m_selectEvent then
		local offset = tab:getContentOffset()
		self.m_selectEvent:emit(offset)
		if not self.m_isFirstTime then
			self.ui.m_goPrev:setVisible(offset.x < 0)
			local roundInfo = self.m_data.lotteryInfoArray
			local cellNum = roundInfo and #roundInfo or 0
			local r_x = -(cellNum - 1) * CELL_SIZE
			self.ui.m_goNext:setVisible(offset.x > r_x)
		end
	end
end

function LuckyDrawSkinView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
end

-- 更新界面
function LuckyDrawSkinView:updateView(data)
    if table.isNilOrEmpty(data) then
        return
	end
	self.m_data = data
	local fromReqRwd = false
	if data._fromReqRwd then
		fromReqRwd = true
		data._fromReqRwd = nil
	end
	
	-- cell数据
	local skinDataTbl = string.split(data.showInfo, '|')
	local roundInfo = data.lotteryInfoArray
    local maxIdx = #roundInfo - 1
	self.m_roundInfo = roundInfo
	local tableData = clone(roundInfo)
	table.insert(tableData, {})
	table.insert(tableData, 1, {})
	for k,v in ipairs(tableData) do
		if not table.isNilOrEmpty(v) then
			v.selectEvent = self.m_selectEvent
			v.maxIdx = maxIdx
			v.skinData = skinDataTbl[k-1]
			v.ctl = self:getMgrIns()
			v.isFirstTime = self.m_isFirstTime
		end
	end
	if self.m_isFirstTime then
		self.ui.m_contentTable:setVisible(false)
		self:setTableViewDataSource("m_contentTable", tableData)
		self.m_hadInit = true
		local sequenceStart = cc.Sequence:create(utils.getDelayAction( 1.5, function (  )
			self.ui.m_contentTable:setVisible(true)
			self.ui.m_viewBg:setColor(cc.c3b(150, 150, 150))
			self.ui.m_startNode:setVisible(false)
			self.ui.m_animNode:setVisible(true)
		end ))
		local sequenceCellTbl = {}
		for i = 1, #roundInfo do
			local sequence = cc.Sequence:create(utils.getActionEndDelay( 2.5, function (  )
				self:setCurRoundOffsetInDuration(i, MOVE_TIME)
			end ))
			table.insert(sequenceCellTbl, sequence)
		end
		local moveCellSeq = cc.Sequence:create(unpack(sequenceCellTbl))
		local sequenceEnd = cc.Sequence:create(cc.CallFunc:create(function (  )
			self.ui.m_noticeNode:setVisible(true)
			self.ui.m_bottomNode:setVisible(true)
			local curRound = self:getMgrIns():getCurRound()
			self.m_isFirstTime = false
			for k,v in ipairs(tableData) do
				if not table.isNilOrEmpty(v) then
					v.isFirstTime = false
				end
			end
			self:setTableViewDataSource("m_contentTable", tableData)
			self:setTableViewByRound(curRound)
			self.ui.m_startBtn:setVisible(false)
		end ))
		self:runAction(cc.Sequence:create(sequenceStart, moveCellSeq, sequenceEnd))
	else
		self.ui.m_viewBg:setColor(cc.c3b(150, 150, 150))
		self.ui.m_startNode:setVisible(false)
		self.ui.m_startBtn:setVisible(false)
		self.ui.m_noticeNode:setVisible(true)
		self.ui.m_bottomNode:setVisible(true)
		local offset = self.ui.m_contentTable:getContentOffset()
		self:setTableViewDataSource("m_contentTable", tableData)
		if not self.m_hadInit or fromReqRwd then
			self.m_hadInit = true
			local curRound = self:getMgrIns():getCurRound()
			self:setTableViewByRound(curRound)
		else
			self.ui.m_contentTable:setContentOffset(offset)
			if self.m_selectEvent then
				self.m_selectEvent:emit(offset)
			end
		end
	end

	-- 已获取获奖码
	local myKeyTbl = {}
	local curKeyCount = 0
	if not string.isNilOrEmpty(data.userNumber) then
		myKeyTbl = string.split(data.userNumber, ';')
		curKeyCount = not string.isNilOrEmpty(data.userNumber) and #myKeyTbl or 0
		for k,v in ipairs(myKeyTbl) do
			local keyNode = self.m_keyNodeTbl[k]
			local param = {
				isWinning = self:getMgrIns():isWinningByKey(v),
				labelText = v
			}
			keyNode:refresh(param)
		end
	end
	self.m_myKeyTbl = myKeyTbl
	-- 中奖信息
	local luckyKeys = table.concat({getLang('9461510'), ':', curKeyCount,'/', data.maxNum})
    self.ui.m_luckyKeyTxt:setString(luckyKeys)
    local luckyKeyTxtSize = self.ui.m_luckyKeyTxt:getContentSize()
	self.ui.m_btnLuckyKey:setPositionX(350 + luckyKeyTxtSize.width / 2)
	self:refreshNoticeList()
end

function LuckyDrawSkinView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_labelTitle:setString(getLang("9461500"))
	self:updateTimer()
	self:getMgrIns():reqData()
end

function LuckyDrawSkinView:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function LuckyDrawSkinView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461513")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function LuckyDrawSkinView:updateTimer()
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

function LuckyDrawSkinView:onGotoClick(pSender)
    if utils.delayClickBtn( pSender, 1 ) then
		return
	end
    -- 前往礼包购买打点
	local now = getWorldTime()
	LogController:postEventLog("LuckyDrawSkin_GotoGoldBuy", { TIME = now })
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

function LuckyDrawSkinView:onBtnLuckyKey()
	if table.isNilOrEmpty(self.m_myKeyTbl) then
		CCCommonUtilsForLua:call("flyHint", "", "",getLang('5600250'))
		return 
	end
    local view = Drequire("game.activity.LuckyDrawSkin.LuckyDrawSkinMykeysView"):create(self.m_myKeyTbl)
    PopupViewController:addPopupView(view)
end

function LuckyDrawSkinView:onBtnResult()
	if table.isNilOrEmpty(self.m_data) then
		return
	end
    local view = Drequire("game.activity.LuckyDrawSkin.LuckyDrawSkinResult"):create(self.m_data)
    PopupViewController:addPopupView(view)
end

function LuckyDrawSkinView:refreshNoticeList()
	local curTime = getTimeStamp() * 1000
	local data = table.findAll(self.m_roundInfo, function(cur)
		return curTime > atoi(cur.openTime) and not string.isNilOrEmpty(cur.lotteryNumber)
	end)
	if table.isNilOrEmpty(data) then
		return
	end

	local noticeList = self:parseNoticeList(data)
    local showInfoLimit = #noticeList
	if table.isNilOrEmpty(noticeList) or atoi(showInfoLimit) == 0 then
		self.ui.m_notRefeshTxt:setVisible(true)
		return
	end
	self.m_noticeList = noticeList
	local noticeLimitList = {}
	if tonumber(showInfoLimit) < #noticeList then
		noticeLimitList = table.sub(noticeList, 1, showInfoLimit)
	else
		noticeLimitList = noticeList
	end
	self.m_noticeLimitList = noticeLimitList
	self.ui.m_notRefeshTxt:setVisible(false)
	local circleNodeSize = self.ui.m_circleNode:getContentSize( )
	local oneNodeHeight = circleNodeSize.height / MAXSHOWNUM
	self.m_noticeNodeHeight = oneNodeHeight

	local node = cc.Node:create()
	local showNum = #noticeLimitList > MAXSHOWNUM and MAXSHOWNUM + 1 or #noticeLimitList
	local heightNoticeTbl = {}
	local nodeNoticeTbl = {}
	for i = 1, showNum do
		local param = noticeLimitList[i]
		local n_label = Drequire('game.activity.LuckyDrawSkin.LuckyDrawSkinNoticeCell'):create(param)
        n_label:setAnchorPoint(ccp(0.5, 0))
		local height = (MAXSHOWNUM - i) * oneNodeHeight
		n_label:setPosition(cc.p(320, height))
		node:addChild(n_label)
		table.insert(heightNoticeTbl, height)
		table.insert(nodeNoticeTbl, n_label)
	end
	self.m_heightNoticeTbl = heightNoticeTbl
	self.m_nodeNoticeTbl = nodeNoticeTbl
	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setViewSize(circleNodeSize)
	scrollView:addChild(node)
	self.ui.m_circleNode:removeAllChildren()
	self.ui.m_circleNode:addChild(scrollView)

	self.m_maxShowNoticeIdx = MAXSHOWNUM + 1
	if not table.isNilOrEmpty(heightNoticeTbl) and #noticeLimitList > MAXSHOWNUM then
		local sequence = cc.Sequence:create(utils.getDelayAction( 1, function (  )
			if not self:isAciontRun() then
				self:spinNodes()
			end
		end ))
		local action = cc.RepeatForever:create(sequence)
		node:runAction(action)
	end
end

function LuckyDrawSkinView:parseNoticeList(data)
	local noticeList = {}
	for k,v in ipairs(data) do
		local lotteryNumberTbl = string.split(v.lotteryNumber, ';')
		for k2,v2 in ipairs(lotteryNumberTbl) do
			local noticeData = {}
			noticeData.dialog_id = '9461503'	--9461503=中奖码{0}获得{1}
			noticeData.lottery_num = v2
			local rwdData = self:getMgrIns():getRewards(v.reward)
			local item_id = rwdData.data[1].value.id
			local item_name = utils.getItemNameByItemId(item_id)
			noticeData.item_name = item_name
			table.insert(noticeList, noticeData)
		end
	end
	return noticeList
end

function LuckyDrawSkinView:spinNodes( )
	if table.isNilOrEmpty(self.m_nodeNoticeTbl) then
		return
	end
	for k,v in ipairs(self.m_nodeNoticeTbl) do
		v.isRuningAction = true
		local cur_y = v:getPositionY()
		local after_y = cur_y + self.m_noticeNodeHeight
		local actionTime = 0.4
		local function callback()
			v.isRuningAction = false
			v:setPositionY(after_y)
			local top_y = MAXSHOWNUM * self.m_noticeNodeHeight
			local maxShowDataNum = #self.m_noticeLimitList
			local maxShowIdx = self.m_maxShowNoticeIdx + 1 > maxShowDataNum and 1 or self.m_maxShowNoticeIdx + 1
			if after_y == top_y then
				v:setPositionY(-self.m_noticeNodeHeight)
				local param = self.m_noticeLimitList[maxShowIdx]
				v:refreshCell(param)
			end
			if not self:isAciontRun() then
				self.m_maxShowNoticeIdx = maxShowIdx
			end
		end
		local moveto = cc.MoveTo:create(actionTime, cc.p(320, after_y))
		local func = cc.CallFunc:create(callback)
		local sequence = cc.Sequence:create(moveto, func)
		v:runAction(sequence)
	end
end

function LuckyDrawSkinView:isAciontRun( )
	return table.find(self.m_nodeNoticeTbl, function ( cur )
		return cur.isRuningAction
	end)
end

function LuckyDrawSkinView:onGoPrev(pSender)
	if utils.delayClickBtn( pSender, MOVE_TIME ) then
		return
	end
	local offset = self.ui.m_contentTable:getContentOffset()
	local pre_x = (math.ceil(-offset.x/CELL_SIZE) - 1) * -CELL_SIZE
	pre_x = pre_x > 0 and 0 or pre_x
	self.ui.m_contentTable:setContentOffsetInDuration(ccp(pre_x, 0), MOVE_TIME)
end

function LuckyDrawSkinView:onGoNext(pSender)
	if utils.delayClickBtn( pSender, MOVE_TIME ) then
		return
	end
	local offset = self.ui.m_contentTable:getContentOffset()
	local next_x = (math.floor(-offset.x/CELL_SIZE) + 1) * -CELL_SIZE
	local roundInfo = self.m_data.lotteryInfoArray
	local cellNum = roundInfo and #roundInfo or 0
	local r_x = -(cellNum - 1) * CELL_SIZE
	next_x = next_x < r_x and r_x or next_x
	self.ui.m_contentTable:setContentOffsetInDuration(ccp(next_x, 0), MOVE_TIME)
end

function LuckyDrawSkinView:setTableViewByRound(round)
	local roundInfo = self.m_data.lotteryInfoArray
	local tmpRound = round >= #roundInfo and #roundInfo - 1 or round
	tmpRound = round < 1 and 1 or round
	local offsetx = -CELL_SIZE * (tmpRound-1)
	self.ui.m_contentTable:setContentOffset(ccp(offsetx, 0))
	if self.m_selectEvent then
		local offset = self.ui.m_contentTable:getContentOffset()
		self.m_selectEvent:emit(offset)
	end
end

function LuckyDrawSkinView:setCurRoundOffsetInDuration(round, dt)
	local roundInfo = self.m_data.lotteryInfoArray
	local tmpRound = round >= #roundInfo and #roundInfo - 1 or round
	tmpRound = round < 1 and 1 or round
	local offsetx = -CELL_SIZE * (tmpRound-1)
	self.ui.m_contentTable:setContentOffsetInDuration(ccp(offsetx, 0), dt or MOVE_TIME)
end

return LuckyDrawSkinView