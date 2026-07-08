-- @Author:fenghaibin 
-- @Date: 2020-04-15
-- @Description: 命运之子主页面
local DestinyChildView = class("DestinyChildView", function() 
    return cc.Layer:create() 
end)

local DIVINATION_PERIOD = 1
local EXPLORATION_PERIOD = 2
local SEAL_PERIOD = 3

function DestinyChildView:create(viewSize)
	local view = DestinyChildView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"DestinyChildView.ccbi",0,viewSize,true,
    	{"onBtnBuy","onBtnRecord","onClickBtnHp","onBtnDivine"})
    view.ctl = require("game.WelfareIntegrate.DestinyChild.DestinyChildMgr").getInstance()
	if view:initView() then 
    	return view 
    end
end

function DestinyChildView:initView()
	self:initAnimAndParNode()
	self:initClickTime( )
	self.m_libaoRwdNodeSize = self.ui.m_libaoRwdNode:getContentSize()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecord, getLang("9800250")) -- 9800250=开启记录
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDivine, getLang("9800252"))	-- 9800252=占卜
	self.ui.m_btnBuy:setEnabled(false)
	self.ui.m_libaoNode:setVisible(false)

	self.periodTbl = {
		["0"] = EXPLORATION_PERIOD,
		["1"] = DIVINATION_PERIOD,
		["2"] = SEAL_PERIOD,
	}
	self.ui.m_disPicNode:setVisible(false)

	self.m_sprLabel = utils.getExtendClass( "spriteLabel", true ).create("000000",{
		["0"] = "Num_tmzz_0.png", ["1"] = "Num_tmzz_1.png", ["2"] = "Num_tmzz_2.png",
		["3"] = "Num_tmzz_3.png", ["4"] = "Num_tmzz_4.png", ["5"] = "Num_tmzz_5.png",
		["6"] = "Num_tmzz_6.png", ["7"] = "Num_tmzz_7.png", ["8"] = "Num_tmzz_8.png",
		["9"] = "Num_tmzz_9.png", ["A"] = "Num_tmzz_a.png", ["B"] = "Num_tmzz_b.png",
		["C"] = "Num_tmzz_c.png", ["D"] = "Num_tmzz_d.png", ["E"] = "Num_tmzz_e.png",
		["F"] = "Num_tmzz_f.png", ["G"] = "Num_tmzz_g.png", ["H"] = "Num_tmzz_h.png",
		["I"] = "Num_tmzz_i.png", ["J"] = "Num_tmzz_j.png", ["K"] = "Num_tmzz_k.png",
		["L"] = "Num_tmzz_l.png", ["M"] = "Num_tmzz_m.png", ["N"] = "Num_tmzz_n.png",
		["O"] = "Num_tmzz_o.png", ["P"] = "Num_tmzz_p.png", ["Q"] = "Num_tmzz_q.png",
		["R"] = "Num_tmzz_r.png", ["S"] = "Num_tmzz_s.png", ["T"] = "Num_tmzz_t.png",
		["U"] = "Num_tmzz_u.png", ["V"] = "Num_tmzz_v.png", ["W"] = "Num_tmzz_w.png",
		["X"] = "Num_tmzz_x.png", ["Y"] = "Num_tmzz_y.png", ["Z"] = "Num_tmzz_z.png",
	},{self.ui.m_disPic1,self.ui.m_disPic2,self.ui.m_disPic3,
		self.ui.m_disPic4,self.ui.m_disPic5,self.ui.m_disPic6})
	self:addChild(self.m_sprLabel)

	self.ctl:reqData()
	return true
end

function DestinyChildView:initAnimAndParNode( )
	local jsonCandle = "skinparticle/DestinyChildCandle_face.json"
	local atlasCandle = "sk_DestinyChildCandle_face.atlas"
	self:initAnim(self.ui.m_CandleAnimNode, jsonCandle, atlasCandle, "animation")
	local jsonSpell = "skinparticle/DestinyChildSpell_face.json"
	local atlasSpell = "sk_DestinyChildSpell_face.atlas"
	self.spellAnim = self:initAnim(self.ui.m_SpellAnimNode, jsonSpell, atlasSpell, "idle")

	local jsonCrystalBall = "skinparticle/DestinyChildCrystalBall_face.json"
	local atlasCrystalBall = "sk_DestinyChildCrystalBall_face.atlas"
	self.ballAnim = self:initAnim(self.ui.m_CrystalBallAnimNode, jsonCrystalBall, atlasCrystalBall, "idle")
	if self.ballAnim then
		local function CallBack(event)
			if event.animation == "click" and event.type == "complete" then 
				self.ballAnim:setAnimation(0, "loop", true)
				self.ctl:reqDivination()
			end
		end
		self.ballAnim:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
	end
end

function DestinyChildView:initAnim(node, animJson, animAtlas, actStr)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. animJson
    local atlas = rootPath .. animAtlas
	if cc.FileUtils:getInstance():isFileExist(atlas) 
		and cc.FileUtils:getInstance():isFileExist(json) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            animationObj:setAnimation(0, actStr, true)
            node:removeAllChildren()
			node:addChild(animationObj)
			return animationObj
        end
    end
end

function DestinyChildView:initClickTime( )
	local tomorrowtime = GlobalDataCtr.getTomorrowTime()
    cc.UserDefault:getInstance():setIntegerForKey( self.ctl:getLocalMarkKey(), tomorrowtime)
end

function DestinyChildView:onEnter()
	self.ctl:getInfoEvent():add(self.refreshData,self)
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function DestinyChildView:onExit()
	self.ctl:getInfoEvent():remove(self.refreshData,self)
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function DestinyChildView:update()
	local nowTime = getTimeStamp()
	-- local endTime = GlobalDataCtr.getTomorrowTime()
	local endTime = self.ctl:getActEndTime()
	local showTime = self.ctl:getActShowTime()

	if endTime then
		local lastTime = format_time(endTime - nowTime)
		if self.m_data and self.m_data.state == "2" then
			self.ui.m_actTimeTxt:setString(getLang("9800266", lastTime)) --9800266=本期活动已结束，{0}后关闭
		else
			self.ui.m_actTimeTxt:setString(getLang("105805", lastTime))
		end
	end
	if showTime then
		if showTime > nowTime then
			self.aotuFreshData = false
			local lastTime = showTime - nowTime
			self.ui.m_openTimeTxt:setString(format_time(lastTime))
		else
			self.ui.m_openTimeTxt:setString(format_time(0))
			if not self.aotuFreshData then
				self.aotuFreshData = true
				self.ctl:reqData()
			end
		end
	end
end

function DestinyChildView:refreshData(tbl)
	self.m_data = tbl
	-- utils.dump(self.m_data, "refreshData~~~")
	if table.isNilOrEmpty(self.m_data) then
		return
	end

	self:pushUpdateTipCountMsg()
	self:refreshView()
	self:refreshNotice(self.m_data)
end

function DestinyChildView:refreshNotice( data )
	if data and not table.isNilOrEmpty( data.noticeHistoryArray )  then
		if self.m_speakCell then
			self.m_speakCell:resetData(data.noticeHistoryArray)
			return
		end
		local cell = utils.getExtendClass( 'speakerSystem',true ):create(data.noticeHistoryArray,
			function ( cur )
				return self.ctl:parseSpeaker(cur)
			end,{color=cc.c3b(184,172,132)}
		)
		if cell then
			self.m_speakCell = cell
			self.ui.node_flySystem:addChild(cell)
		end
	end
end

function DestinyChildView:refreshView()
	if self.m_data.showWheelNum then
		self.ui.m_roundLabel:setString(getLang("9800262",self.m_data.showWheelNum))	-- 9800262=第{0}轮
	end

	if not string.isNilOrEmpty(self.m_data.onlyCode) and self.m_data.canDivination == "0" then
		self.ui.m_disPicNode:setVisible(true)
		self.m_sprLabel:setString(self.m_data.onlyCode)
		if self.ballAnim then
			self.ballAnim:setAnimation(0, "loop", true)
		end
	else
		self.ui.m_disPicNode:setVisible(false)
	end

	local rewData = self.ctl:getRewards(self.m_data.lotteryReward)
	local goods_id = rewData.data[1].value.id
	local goods_num = rewData.data[1].value.num
	local goods_icon = utils.makeGoodsIcon(goods_id,goods_num,nil,{"icon_kuang.png",
        94,1,{cc.c3b(255, 255, 255),20} })
	self.m_curIcon = goods_icon
	self.ui.m_rwdNode:removeAllChildren()
	self.ui.m_rwdNode:addChild(goods_icon)

	self:refreshPeriod()

	local exchangeData = self.ctl:getExchangeItemData()
	-- utils.dump(exchangeData, "refreshView~~~")
	if exchangeData and self.m_data.canBuy == "1" then
		self.exchangeData = exchangeData
		self.ui.m_libaoNode:setVisible(true)
		self:createLibaoItems(exchangeData)
	else
		self.exchangeData = nil
		self.ui.m_libaoNode:setVisible(false)
	end
end

function DestinyChildView:refreshPeriod()
	local period = self.periodTbl[self.m_data.state]
	self.ui.m_btnBuy:setVisible(self.m_data.canBuy == "1")
	if period == DIVINATION_PERIOD then
		self.ui.m_modeLabel:setString(getLang("9800263")) -- 9800263=占卜期
		self.ui.m_btnBuy:setEnabled(self.m_data.canBuy == "1")
		self.ui.m_btnDivine:setEnabled(self.m_data.canDivination == "1")
		if self.spellAnim then
			self.spellAnim:setAnimation(0, "idle", true)
		end
	elseif period == EXPLORATION_PERIOD then
		self.ui.m_modeLabel:setString(getLang("9800264")) -- 9800264=探索期
		self.ui.m_btnBuy:setEnabled(false)
		self.ui.m_btnDivine:setEnabled(false)
		if self.spellAnim then
			self.spellAnim:setAnimation(0, "loop", true)
		end
	elseif period == SEAL_PERIOD then
		self.ui.m_modeLabel:setString(getLang("9800265")) -- 9800265=封印期
		self.ui.m_disPicNode:setVisible(false)
		self.ui.m_btnBuy:setEnabled(false)
		self.ui.m_btnDivine:setEnabled(false)
		self.ui.m_roundTime:setVisible(false)
		self.ui.m_roundNumNode:setVisible(false)
		if self.ballAnim then
			self.ballAnim:setAnimation(0, "idle", true)
		end
		if self.spellAnim then
			self.spellAnim:setAnimation(0, "idle", true)
		end
	end
end

function DestinyChildView:createLibaoItems( exchangeItem )
	local price = LuaController:call("getDollarString", exchangeItem.dollar, exchangeItem.product_id)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, price)

	local p_arr = string.splitNSep( exchangeItem.item, "|;" )
	local rewardData = {}
	for k,v in ipairs(p_arr) do
		local data = {
			type = v[3] or "7",
			value = {
				id = v[1],
				num = v[2] or "1"
			}
		}
		table.insert(rewardData,data)
	end
	-- utils.dump(rewardData,"createLibaoItems~~~")
	self:createIcons(rewardData, self.ui.m_libaoRwdNode, self.m_libaoRwdNodeSize)
end

function DestinyChildView:createIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 50
	local iconCellWidth = 70
	local rewardNum = rwdData and #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local freeRwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
			iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),14} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
	rootNode:addChild(freeRwdIcons)
end

function DestinyChildView:onClickBtnHp()
	-- local view = Drequire("game.WelfareIntegrate.DestinyChild.DestinyChildInfoView"):create()
	-- PopupViewController:addPopupView(view)
	utils.showHelp(getLang("9800251"),getLang("9800249"))
end

function DestinyChildView:onBtnRecord( )
	local view = Drequire("game.WelfareIntegrate.DestinyChild.DestinyChildRecordView"):create()
	PopupViewController:addPopupView(view)
end

function DestinyChildView:onBtnBuy( pSender )
	if utils.delayClickBtn( pSender, 1.5 ) then
		return
	end
	if self.exchangeData then
		self.ui.m_btnBuy:setEnabled(false)
		LiBaoController.getInstance():callPayment(self.exchangeData.id)
	end
end

function DestinyChildView:onBtnDivine( pSender )
	if utils.delayClickBtn( pSender, 2.5 ) then
		return
	end
	if self.ballAnim then
		self.ui.m_btnDivine:setEnabled(false)
		self.ballAnim:setAnimation(0, "click", true)
	end
end

function DestinyChildView:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateDestinyChild"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function DestinyChildView:payFinished()
    self.ctl:reqData()
end

return DestinyChildView