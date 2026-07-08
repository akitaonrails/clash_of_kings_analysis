-- @Author: tangwen
-- @Desc:   丰收礼金 主界面
-- @Note:   None
local WindmillView = class("WindmillView", PopupBaseView)

function WindmillView:ctor(data)
    CCLoadSprite:call("loadDynamicResourceByName", "Windmill_face")
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"WindmillView.ccbi",0,viewSize,true,
    	{"onRefreshClick","onGotoClick","onClickBtnTip","onClickBtnInfo","onSpeakerClick"})
    self:initView(data)
end

function WindmillView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang('9461305'))
end

function WindmillView:onCleanup()
	self:getMgrIns():getLotteryEvent():remove(self.onLotteryResp,self)
end

function WindmillView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WindmillView:initView(data)
	self.m_data = data
	self.m_notiTag = 12
	-- data = utils.jsonDecode( [[{"para4":"1","endTime":"1582905600000","taskEndTime":"1582819200000","addingTime":"1580888197","para5":"100","lotteryPrice":"10","speakersArray":{},"infoDic":{},"myScore":"0","startTime":"1580832000000","_cok_":"888241000100","lotteryArray":[{"goodsType":"3","goodsNum":"1","goodsId":"4910101","power":"18","canLotteryNum":"1","lotteryNum":"0","lotteryLimit":"1"},{"goodsType":"1","goodsNum":"1","goodsId":"36002354","power":"100","canLotteryNum":"1","lotteryNum":"0","lotteryLimit":"1"},{"goodsType":"1","goodsNum":"400","goodsId":"36001516","power":"35","canLotteryNum":"1","lotteryNum":"0","lotteryLimit":"1"},{"goodsType":"1","goodsNum":"1","goodsId":"214502","power":"70","canLotteryNum":"5","lotteryNum":"0","lotteryLimit":"5"},{"goodsType":"1","goodsNum":"1","goodsId":"212734","power":"100","canLotteryNum":"10","lotteryNum":"0","lotteryLimit":"10"},{"goodsType":"1","goodsNum":"50","goodsId":"215456","power":"100","canLotteryNum":"20","lotteryNum":"0","lotteryLimit":"20"},{"goodsType":"1","goodsNum":"20","goodsId":"36001516","power":"200","canLotteryNum":"-1","lotteryNum":"0","lotteryLimit":"-1"},{"goodsType":"1","goodsNum":"15","goodsId":"211316","power":"1000","canLotteryNum":"-1","lotteryNum":"0","lotteryLimit":"-1"},{"goodsType":"1","goodsNum":"10","goodsId":"212769","power":"1000","canLotteryNum":"-1","lotteryNum":"0","lotteryLimit":"-1"},{"goodsType":"1","goodsNum":"50","goodsId":"200208","power":"1000","canLotteryNum":"-1","lotteryNum":"0","lotteryLimit":"-1"}]}]] )
	
	local leaf_num = #data.lotteryArray
	self.m_leaf_num = leaf_num
	local wheel_cp = utils.getExtendClass( 'spinWheel',true ):create(self.ui.m_wheelNode,leaf_num)
	self.m_wheel_cp = wheel_cp

	local leaf_class = Drequire('game.activity.Windmill.WindmillLeaf')
	local slice_rad = math.pim2 / leaf_num
	self.m_leaf_arr = {}
	for i=1,leaf_num do
		local rad = (i-1) * slice_rad
		local ln = leaf_class:create(data.lotteryArray[i])
		self.ui.m_wheelRoot:addChild(ln,-1)
		table.insert(self.m_leaf_arr,ln)
		ln:setRotationFunc(math.radian2angle(rad))
	end

	-- utils.requestServer( 'foisongift.data', nil, nil, function ( tbl )
	-- 	utils.dump( tbl, 'foisongift.data,,,' )
	-- end )

	local staticTextArr = {
		-- {self.ui.m_myScore,getLang( "9461310" ) },
		-- {self.ui.m_bottomTxt1,getLang( "9461287" ) },
		-- {self.ui.m_luckTxt,getLang( "9461288" ) },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	local btns = {
		{self.ui.m_refreshBtn,getLang( "9461312" , data.lotteryPrice) },
		{self.ui.m_gotoBtn,getLang( "9461308" ) },
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end

	self.ui.m_speakerBtn:setVisible( false )

	self.m_inLotteryCp = utils.getExtendClass( 'tempDurationFlag',true ):create(self,'m_inLottery',true,10)

	self:refreshScore(data)
	self:refreshNotice(data)

	utils.attachBackFrom(self,self:getMgrIns():getActId())
	self:getMgrIns():getLotteryEvent():add(self.onLotteryResp,self)
end

function WindmillView:refreshNotice( data )
	if data and not table.isNilOrEmpty( data.speakersArray )  then
		if self.m_speakCell then
			self.m_speakCell:resetData(data.speakersArray)
			return
		end

		local action = cc.Sequence:create(cc.DelayTime:create(2), cc.CallFunc:create(function (  )
			local cell = utils.getExtendClass( 'speakerSystem',true ):create(data.speakersArray,function ( cur )
				return self:getMgrIns():parseSpeaker(cur)
			end,{color=cc.c3b(184,172,132)})

			if cell then
				self.m_speakCell = cell
				self.ui.node_flySystem:addChild(cell)
				self.ui.m_speakerBtn:setVisible( true )
			end
		end))
	    self:runAction(action)	
	end
end

function WindmillView:refreshScore( data )
	self.ui.m_myScore:setString(getLang('9461310',utils.splitNum( data.myScore )))
end

function WindmillView:onLotteryResp( tbl )

	self:refreshScore(tbl)

	local la = tbl and tbl.lotteryResultArray
	if not la then
		return
	end

	local find_arr = {}
	local find_idx = nil
	for _,v in ipairs(la) do
		local itemId = v.itemId

		local findInfo,idx = table.find(self.m_data.lotteryArray,function ( cur )
			return cur.goodsId == itemId
		end)

		if not find_idx then
			find_idx = idx
		end

		if findInfo then
			table.insert(find_arr,{v,findInfo})
		end
	end

	if find_idx then
		local itemArray = {}
		for _,v in ipairs(find_arr) do
			local find_item = table.find(itemArray,function ( cur )
				return cur.value.itemId == v[2].goodsId
			end)
			if find_item then
				find_item.value.rewardAdd = tostring( (tonumber( find_item.value.rewardAdd) or 0) + tonumber( v[1].addNum) )
			else
				local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,v[2].goodsType)
				table.insert(itemArray,{
					type = item_cp:getRewardType(),
					value = {itemId=v[2].goodsId,rewardAdd=v[1].addNum}}
				)
			end
		end
		
		local next_stop = (self.m_leaf_num - find_idx + 1) % self.m_leaf_num
		self.m_wheel_cp:spinWheel(next_stop,function (  )
			utils.flyRewardAfterPushed( itemArray )

			self:setEffect(true,self.m_leaf_arr[find_idx])
			self.m_inLotteryCp:set(false)
		end)
	else
		assert(false,'no such goods ')
	end

	self:refreshNotice(tbl)
end

function WindmillView:setEffect( isShow,leaf_idx )
	if self.m_prevShow == isShow and self.m_leafShowIdx == leaf_idx then
		return
	end
	self.m_prevShow = isShow
	self.m_leafShowIdx = leaf_idx

	local animaObj = self.m_animaObj
	if not animaObj then
	    animaObj = utils.createSpine( 'WindmillEff_face', 'animation' )
		self.ui.m_wheelRoot:addChild(animaObj,10)
	    self.m_animaObj = animaObj
	end

	animaObj:setVisible( isShow )
	if isShow then
		animaObj:setPosition( utils.convertToNodeCoord(self.ui.m_wheelRoot,leaf_idx.m_iconRoot) )
	end
end

function WindmillView:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.Windmill.WindmillMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function WindmillView:onRefreshClick( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	if self.m_inLottery then
		return
	end

	self:setEffect(false)

	local flag,times = self:canMultiLottery()

	times = math.min(times,self:getMgrIns():getMaxLotterNumAtOnce())
	
	if flag then
		local price = tonumber(self.m_data.lotteryPrice)
		self:showMulChooseView(times,price,function ( tnum )
			self.m_inLotteryCp:set(true)
			self:getMgrIns():requestLoterry(math.max(1,tnum))
		end)
	else
		if self:canSingleLottery() then
			self.m_inLotteryCp:set(true)
			self:getMgrIns():requestLoterry(1)
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461301"))
		end
	end
end

function WindmillView:onGotoClick( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	local mgrIns = self:getMgrIns()
	self:closeSelf()
	mgrIns:gotoConsumeCoin()
end

function WindmillView:onClickBtnTip( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	local params = {}
    params.title = getLang("102271")
    params.info = getLang("9461314",self.m_data.para5,self.m_data.para4,self.m_data.lotteryPrice)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function WindmillView:onClickBtnInfo( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	local params = {}
    params.title = getLang("102271")
    params.info = getLang("9461313",self.m_data.para5,self.m_data.para4,self.m_data.lotteryPrice)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function WindmillView:showMulChooseView( maxNum, price, func )
	local view = Drequire("game.activity.Windmill.WindmillConfirm"):create(maxNum,price,func)
	PopupViewController:addPopupView(view)
end

function WindmillView:canMultiLottery(  )
	return self:getMgrIns():canMultiLottery(self.m_data)
end

function WindmillView:canSingleLottery(  )
	return self:getMgrIns():canSingleLottery(self.m_data)
end

function WindmillView:onSpeakerClick( pSender,event )
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	if table.isNilOrEmpty( self.m_data.speakersArray ) then
		return
	end

	local view = Drequire("game.activity.Windmill.WindmillPreview"):create(self.m_data.speakersArray)
	PopupViewController:addPopupView(view)
end

return WindmillView