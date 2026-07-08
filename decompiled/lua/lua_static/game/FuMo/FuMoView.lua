

local FuMoView = class("FuMoView", function()
    return PopupBaseView:create()
end)
FuMoView.__index = FuMoView
local FuMoBuffInfoCell = Drequire('game.FuMo.FuMoBuffInfoCell')
local msg_ack_seletec_item = "msg_ack_seletec_item_fumo"

function FuMoView.create(tblParams)
	local view = FuMoView.new()
	Drequire("game.FuMo.FuMoView_ui"):create(view, 0)
	if view:initView(tblParams) == false then
		return nil
	end
  	return view
end

function FuMoView:initView(tblParams)
	dump(tblParams,"FuMoView:initView+++")
	self.ui.m_titleTxt:setString(getLang("9200684"))	--9200684=附魔
	self.goodsId = tblParams.goodsId or "" 

	local name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.goodsId, "name")
	self.ui.m_titleLabel:setString(getLang(name))
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_fumoBtn, getLang("9200684"))	--9200684=附魔

	local iconPic = CCLoadSprite:call("createSprite", "icon_fumo_zibaoshi.png") --213782
	if iconPic then
		iconPic:setScale(0.45)
        self.ui.m_nodeItem:addChild(iconPic)
	end

	local function addWorld(  )
		local arr = CCArray:create()
		arr:addObject(CCInteger:create(self.goodsId))
		local world = VirtualWorld:call("createForLua", arr)
		if nil ~= world then
			world:call("showLensStretching", 0.8, 0)
			world:setPosition(ccp(-300, -600))
			self.ui.m_picNode:addChild(world,-3000)
			if CCCommonUtilsForLua:call("checkBeIphoneX") then
				-- world:setPosition(ccp(0, 200))
			end
		end
	end
	addWorld()
	return true
end

function FuMoView:updateBufLv(curSkinLv,curSkinScore,nextSkinScore)
	if not curSkinLv then
		curSkinLv = FuMoController:getSkinLv(self.goodsId)
		curSkinScore = FuMoController:getSkinScore(self.goodsId)
		nextSkinScore = FuMoController:getNextSkinScore(self.goodsId)
	end
	dump(curSkinLv, "FuMoView:updateBufLv curSkinLv+++")
	dump(curSkinScore, "FuMoView:updateBufLv curSkinScore+++")
	dump(nextSkinScore, "FuMoView:updateBufLv nextSkinScore+++")
	
	local nextBuff = FuMoController:getNextBuff(self.goodsId, tostring(curSkinLv))
	-- dump(nextBuff, "nextBuff+++")

	self.curSkinLv = curSkinLv
	self.curSkinScore = curSkinScore
	self.ui.m_curLv:setString("Lv"..curSkinLv)
	if nextSkinScore == -1 then 
		self.ui.m_tipsProLabel:setString(getLang("9200287")) --9200287=已达最大值
		self.ui.m_tipsProSprite:setScaleX(1)
	else
		self.ui.m_tipsProLabel:setString(curSkinScore..'/'..nextSkinScore)
		local process = math.min(1, curSkinScore / nextSkinScore)
		self.ui.m_tipsProSprite:setScaleX(process)
	end
	
	if self.scrollView == nil then
		local scrollView = cc.ScrollView:create()
	    scrollView:setViewSize(self.ui.m_tipsListNode:getContentSize())
	    scrollView:setPosition(cc.p(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	    self.ui.m_tipsListNode:addChild(scrollView)
	    self.scrollView = scrollView
	end

	self.scrollView:getContainer():removeAllChildren()
	local cH = self.ui.m_tipsListNode:getContentSize().height
    local height = 0
    local mainNode = cc.Node:create()
	if nextSkinScore ~= -1 then
		local list = string.split(nextBuff.skill_dialog, '|')
		if list then
			for i=1,#list do
				local title = nil
				if i == 1 then
					title = getLang('9200277') -- 9200277=下档加成：
				end

				local content = nil
				local config = string.split(list[i], ';')
				Dprint("HeroListView:refreshBuff", list[i])
				if config and #config>=2 then
					content = getLang(config[1], config[2])
				end

		    	local cell = FuMoBuffInfoCell:create(title, content, cc.c3b(147,147,147))

		    	mainNode:addChild(cell)
		    	height = height + 30
		    	cell:setPosition(cc.p(0, 0 - height))
			end
		end
	else
		-- 9200277=下档加成：
		-- 9200287=已达最大值
		local cell = FuMoBuffInfoCell:create(getLang('9200277'), getLang('9200287'), cc.c3b(147,147,147))
    	mainNode:addChild(cell)
    	height = height + 30
    	cell:setPosition(cc.p(0, 0 - height))
	end

	-- 当前总加成
	height = height + 10
	local curTotalBuff = FuMoController:getCurTotalBuff(self.goodsId, tostring(self.curSkinLv))
	local index = 1
	for k,v in pairs(curTotalBuff) do
		local title = nil
		if index == 1 then
			title = getLang('9200294') -- 9200294=当前总加成：
			index = index + 1
		end

		local content = getLang(v.id, v.value)
		local cell = FuMoBuffInfoCell:create(title, content, cc.c3b(132,233,170))

    	mainNode:addChild(cell)
    	height = height + 30
    	cell:setPosition(cc.p(0, 0 - height))
	end

	-- 当前无总加成
	if index == 1 then
		local cell = FuMoBuffInfoCell:create(getLang('9200294'), getLang('108714'), cc.c3b(132,233,170))	--108714=无
    	mainNode:addChild(cell)
    	height = height + 30
    	cell:setPosition(cc.p(0, 0 - height))
	end

    self.scrollView:addChild(mainNode)
    mainNode:setPosition(cc.p(0, height))
    self.scrollView:setContentSize(CCSize(self.ui.m_tipsListNode:getContentSize().width,height))
    self.scrollView:setContentOffset(CCPoint(0, cH - height))

	local myCnt = 0
	local tinfo = ToolController:call("getToolInfoByIdForLua", 213782)
	if tinfo then
		myCnt = tinfo:call("getCNT")
	end
	self.ui.m_itemNumLabel1:setString(CC_ITOA_2K(myCnt)) --我的魔晶

	local needCnt = FuMoController:getNeedMoJinCount(self.goodsId, tostring(curSkinLv))
	self.ui.m_itemNumLabel2:setString(CC_CMDITOA(needCnt)) --需要魔晶
	self.ui.m_itemNumLabel3:setString("/") 
	local enoughMoJin = myCnt>=needCnt
	local canFuMo = enoughMoJin and nextSkinScore ~= -1 
	self.ui.m_fumoBtn:setEnabled(canFuMo)
	self.ui.m_oneKeyfumoBtn:setEnabled(canFuMo)
	self.ui.m_addNode:setVisible(not enoughMoJin)
end

function FuMoView:onTipsButtonClick( )
	dump("FuMoView:onTipsButtonClick+++")
	local bufList = FuMoController:getBufList(self.goodsId)
	if bufList then 
		-- local view = Drequire("game.hero.NewUI_v2.HeroBuffRewardView"):create(bufList)
		local currentLv = tostring(self.curSkinLv)
		for k,v in pairs(bufList) do 
			if v.level == currentLv then 
				v.isCurLevel = true
			else
				v.isCurLevel = nil
			end
		end
		local view = Drequire("game.FuMo.FuMoBuffRewardView"):create(bufList)
		if view then
    		PopupViewController:addPopupView(view)
    	end
    end
end

-- 9200688=消耗{0}金币可将该装扮重生\n重生后将返还{1}魔晶同时重置属性
-- 9200689=重生后返还魔晶数量为：\n{0}
function FuMoView:onRebornButtonClick(  )
	dump(self.goodsId, "FuMoView:onFuMoButtonClick self.goodsId+++")
	dump(self.curSkinLv, "FuMoView:onFuMoButtonClick self.currentLv+++")
	dump(self.curSkinScore, "FuMoView:onFuMoButtonClick self.currentScore+++")
	local gold,mojin =  FuMoController:getRebornGoldMoJin(self.goodsId, tostring(self.curSkinLv), self.curSkinScore)
	local percentMoJin = FuMoController.retMoJinPercent.."%"
	local function confirmFunc()
		local function confirmFunc2()
			local avatarId = FuMoController:getSkinStatusId(self.goodsId)
			dump(avatarId, "FuMoView:onFuMoButtonClick+++")
			dump(self.goodsId, "FuMoView:onFuMoButtonClick self.goodsId+++")
			FuMoController:reqReborn(tostring(avatarId))
		end
    	local dia2 = YesNoDialog:show(getLang("9200689", tostring(mojin)), confirmFunc2)
		dia2:call("showCancelButton")	
	end
	local dia = YesNoDialog:show(getLang("9200688", tostring(gold), percentMoJin), confirmFunc)
	dia:call("showCancelButton")		
end

function FuMoView:onRebornButtonClick2(  )
	if self.curSkinLv <= 1 and self.curSkinScore <= 0 then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200724"))
		return
	end
	if not CCCommonUtilsForLua:isFunOpenByKey("dress_attribute_rebirth_goods") then 
		self:onRebornButtonClick()
		return 
	end
	local gold,chongshengshi,mojin = FuMoController:getRebornNeeds(self.goodsId, tostring(self.curSkinLv), self.curSkinScore)
	self.mojinNum = mojin
	local percentMoJin = FuMoController.retMoJinPercent.."%"
	local params = {}
    params.info = getLang("9200726",tostring(gold), percentMoJin, tostring(chongshengshi) )
    params.items = {{goodsid=gtblGoodsId.chongshengshi,num=chongshengshi,isShowTotalLeft=true},{num=gold,isGold=true}}
    params.callback = confirmFunc
    params.ackMsg = msg_ack_seletec_item
    local view = Drequire("game.CommonPopup.MultiSelectDialog"):create(params)
    PopupViewController:addPopupView(view)
end

function FuMoView:onAddButtonClick(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create("213782"))
end

-- 9200720=一键附魔
-- 9200721=一键附魔会根据您剩余附魔石数量，附魔到最大等级
-- 9200722=附魔石不足，无法附魔
function FuMoView:onOneKeyFuMoBtnClick()
	local avatarId = FuMoController:getSkinStatusId(self.goodsId)
	local function confirmFunc()
		self.ui.m_fumoBtn:setEnabled(false)
		self.ui.m_oneKeyfumoBtn:setEnabled(false)
		FuMoController:reqOneKeyFuMo(tostring(avatarId))
    end
    local dialog = YesNoDialog:call("show", getLang("9200721"), cc.CallFunc:create(confirmFunc))
	dialog:call("showCancelButton")		
end

function FuMoView:onFuMoButtonClick()
	self.ui.m_fumoBtn:setEnabled(false)
	local avatarId = FuMoController:getSkinStatusId(self.goodsId)
	FuMoController:reqFuMo(tostring(avatarId))
end

function FuMoView:onHelpBtnClick()
	local params = {}
    params.title = ""
    params.info = getLang("9200694")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function FuMoView:onRebornMsgBack(  )
	local data = FuMoController.tblRebornBackData
	FuMoController:resetSkinScore(self.goodsId)
	self:updateBufLv()
end

function FuMoView:onFuMoMsgBack(  )
	local data = FuMoController.tblFuMoBackData
	-- dump(data,"FuMoView:onFuMoMsgBack+++")
    self:updateBufLv(tonumber(data.avatarLevel), tonumber(data.avatarExp), tonumber(data.avatarMaxExp))
end

function FuMoView:onAckSelectedItems(dict)
	if dict then 
		local data = dictToLuaTable(dict)
		-- dump(data,"onAckSelectedItems data+++")
		self.selitemIndex = data.selectedItemIndex
		local function confirmFunc2()
			local avatarId = FuMoController:getSkinStatusId(self.goodsId)
			local goodsIndex = 0
			if self.selitemIndex == 1 then 
				goodsIndex = 1
			end
			FuMoController:reqReborn(tostring(avatarId), goodsIndex)
		end
		local dia2 = YesNoDialog:show(getLang("9200689", tostring(self.mojinNum)), confirmFunc2)
		dia2:call("showCancelButton")	
	end
end

function FuMoView:onEnter(  )
	UIComponent:call("getInstance"):call("showPopupView", 1)
	self:updateBufLv()
	registerScriptObserver(self, self.onFuMoMsgBack, "Msg.FuMo.Back")
	registerScriptObserver(self, self.onRebornMsgBack, "Msg.FuMo.Reborn.Back")
	registerScriptObserver(self, self.onAckSelectedItems, msg_ack_seletec_item)
end

function FuMoView:onExit(  )
    unregisterScriptObserver(self, "Dress.Introduction.Data.Back")
    unregisterScriptObserver(self, "Msg.FuMo.Back")
    unregisterScriptObserver(self, "Msg.FuMo.Reborn.Back")
    unregisterScriptObserver(self, msg_ack_seletec_item)
end

return FuMoView