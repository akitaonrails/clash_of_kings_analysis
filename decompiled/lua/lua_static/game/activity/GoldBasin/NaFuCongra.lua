-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-05 20:28:34
local NaFuCongra = class("NaFuCongra", PopupBaseView)
   

function NaFuCongra:create(res,mgrIns)
    local view = NaFuCongra.new()
    Drequire("game.activity.GoldBasin.NaFuCongra_ui"):create(view, 1)
    if view:initView(res,mgrIns) then return view end
end

function NaFuCongra:onEnter()
	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onEnter()
	end

	-- self:runAction(utils.getDelayAction(10,function (  )
	-- 	self:closeSelf()
	-- end))
end

function NaFuCongra:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function NaFuCongra:onExit()
  	if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onExit()
	end
end

function NaFuCongra:onCleanup()
	self.m_mgrIns:getBowlPrayEvent():remove(self.onPrayResp,self)
end

function NaFuCongra:handleRewardResp( res )
	-- self:createItem(res)
end

function NaFuCongra:createItem( data,isIcon,func )
	local tr = self.ui.m_rewardRoot
	local cfg = self.m_isOneReward and self.m_uicfg[1] or self.m_uicfg[2]

	local res = {}

	local posidx = isIcon and 1 or 2
	local scaleidx = 3
	local use_scaleidx = isIcon and 1 or 2
	local sc = cfg[scaleidx][use_scaleidx]

	if self.m_isOneReward then
		local tn = func(data[1],sc)
		tr:addChild(tn)
		tn:setPosition(cfg[posidx])
		table.insert(res,tn)
	else
		local offsetidx = isIcon and 4 or 5
		local tp = cfg[posidx]
		local ts = cfg[offsetidx]

		for i,v in ipairs(data) do
			local tn = func(v,sc)
			local tx,ty = (i-1)%5, math.floor((i-1)/5)
			local pos = cc.p(tp.x + tx * ts.width,tp.y - ty * ts.height)
			tr:addChild(tn)
			tn:setPosition(pos)
			table.insert(res,tn)
		end
	end
	return res
end

function NaFuCongra:isALuckyNumber( num )
	if string.isNilOrEmpty(num) then
		return false
	end
	local luckyNumArr = self.m_luckyNumArr
	if not luckyNumArr then
		local td = self.m_mgrIns:getCurrentData("luckyNum2Percent")
		if not string.isNilOrEmpty(td) then
			luckyNumArr = string.splitNSep(td,"|;")
			self.m_luckyNumArr = luckyNumArr
		end
	end
	if luckyNumArr then
		return table.find(luckyNumArr,function ( cur )
			return num == cur[1]
		end)
	end

	return false
end

function NaFuCongra:_makeNumber( info,sc )
	local tn = cc.Node:create()
	local ts = self.m_isOneReward and cc.size(142,49) or cc.size(85,49)

	local isLucky = self:isALuckyNumber(info.num)
	local t_bg = isLucky and self:getGlowLayer(ts) or
	self:getNumberBg(ts)

	local zo = isLucky and 2 or 0
	tn:addChild(t_bg,zo)
	local addLabel = cc.LabelBMFont:create(info.num, "pve_fnt_title.fnt")
	addLabel:setScale(sc)
	tn:addChild(addLabel,1)
    return tn
end

function NaFuCongra:_makeItem( info,sc )
	local tn = utils.makeGoodsIcon(info.itemId,info.addCount,
		info.skillId and RewardTypeConfig.R_DRAGON_SKILL_ID or RewardTypeConfig.R_GOODS,
		{"icon_kuang.png",
        76,1,{cc.c3b(255, 255, 255),20} })
	tn:setScale(sc)
	if self.m_mgrIns.isBlingItem and self.m_mgrIns:isBlingItem(info.itemId,info.addCount) then
		addBlingParticle(tn, 1.2)
	end
	return tn
end

function NaFuCongra:setNafuEnable( isEnable )
	if self.m_nafuEnable == isEnable then
		return
	end

	self.m_nafuEnable = isEnable

	if isEnable then
		for _,v in ipairs(self.m_buttonArr) do
			v:setScale(0.2)
			v:runAction(cc.Sequence:create(cc.Show:create(),cc.ScaleTo:create(0.4,1)))
		end
	else
		for _,v in ipairs(self.m_buttonArr) do
			v:setVisible(isEnable)
		end
	end

end

function NaFuCongra:initView(res,mgrIns)
	--cclog("NaFuCongra:initView %s",debug.traceback())
	self.m_mgrIns = mgrIns or DataController.GoldBasinControllerInst
	self.m_mgrIns:getBowlPrayEvent():add(self.onPrayResp,self)
	self.m_uicfg = {
		--   @一个物品配置
		{	
			cc.p(0,60),      	-- icon起点
			cc.p(0,-178), 		-- number起点
			{1,1}				--1,icon缩放 2,number缩放
		},
		--   @十个物品配置
		{	
			cc.p(-200,115), 	-- icon起点
			cc.p(-200,-142),	-- number起点
			{1,1},				--1,icon缩放 2,number缩放
			cc.size(100,100),	--icon 横竖间隔
			cc.size(100,60)		--number 横竖间隔
		} 
	}
	self.m_iconActTag = 101
	-- --创建物品
	-- self:createItem(res.itemArray,true,handler(self,self._makeItem))
	-- --创建幸运数字
	-- self:createItem(self.m_luckyNumListStrArr,false,handler(self,self._makeNumber))

	self:refreshUi(res)

	local staticTextArr = {
		{self.ui.m_congraYou,"176899"},
		{self.ui.m_titleTxt,"176900"},
		{self.ui.m_luckyNum,"176901"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end


	self:prepareButton(self.m_mgrIns:getCurrentData())
	self:setNafuEnable(false)

	self:resetTicketIcon()
	self:registerTouchFuncs()
    return true
end

function NaFuCongra:refreshUi( res )
	assert(res.itemArray,'no goods from server')
	
	--
	self.m_data = res
	-- assert(#res.itemArray == #s1_arr,'len is not equal')
	self.m_isOneReward = #res.itemArray == 1
	self.ui.m_rewardRoot:removeAllChildren()

	--创建物品
	local itemArr = self:createItem(res.itemArray,true,handler(self,self._makeItem))
	self:setArrVisible(itemArr,false)
	self:animateArr(itemArr,1)

	local hasLuckyNum = not string.isNilOrEmpty(res.luckyNumListStr)
	if hasLuckyNum then
		-- assert(res.luckyNumListStr,'no goods from server')
		local s1_arr = string.split(res.luckyNumListStr,";")
		self.m_luckyNumListStrArr = {}--s1_arr
		for _,v in ipairs(s1_arr) do
			table.insert(self.m_luckyNumListStrArr,{num=v})
		end
		--创建幸运数字
		local numArr = self:createItem(self.m_luckyNumListStrArr,false,handler(self,self._makeNumber))
		self:setArrVisible(numArr,false)

		self:animateArr(numArr,2)
	end
	self.ui.m_introBg:setVisible(hasLuckyNum)
end

function NaFuCongra:animateArr( itemArr,actTag )
	local act_ses = {}
	local interval_time = 0.02
	local i_len = #itemArr
	for i,v in ipairs(itemArr) do
		table.insert(act_ses,cc.CallFunc:create(function (  )
			-- for _,v1 in ipairs(v) do
				self:animateOne(v)
			-- end
		end))
		if i < i_len then
			table.insert(act_ses,cc.DelayTime:create(interval_time))
		else
			table.insert(act_ses,cc.CallFunc:create(function (  )
				--cclog("action end")
				self:showDragonSkill()
				self:setNafuEnable(true)
			end))
		end
	end
	if self:getActionByTag(actTag) then
		self:stopActionByTag(actTag)
	end
	local act_ = cc.Sequence:create(act_ses)
	act_:setTag(actTag)
	self:runAction(act_)
end

function NaFuCongra:showDragonSkill(  )
	local dragonSkills = table.findAll(self.m_data.itemArray,function ( cur )
		return not not cur.skillId
	end)

	if not table.isNilOrEmpty(dragonSkills) then
		local r = {}
		for _,v in ipairs(dragonSkills) do
			table.insert(r,{type=tostring(RewardTypeConfig.R_DRAGON_SKILL_ID),value={id=v.itemId,num=v.addCount}})
		end

		createTableFlyReward(r)
	end
end

function NaFuCongra:setArrVisible( arr,isVisible )
	for _,v in ipairs(arr) do
		v:setVisible(isVisible)
	end
end

function NaFuCongra:divdeGroup( arr )
	if #arr == 1 then
		return arr
	end

	local res = {}
	if #arr == 10 then
		table.insert(res,{arr[1]})
		for i=2,5 do
			table.insert(res,{arr[i],arr[i + 4]})
		end
		table.insert(res,{arr[10]})
	end
	return res
end

function NaFuCongra:prepareButton( data )
	self.ui.m_TenTimeButton.m_uiarrs = {self.ui.m_txt1,self.ui.m_txt2,self.ui.m_coinSpr1}
    self.ui.m_oneTime.m_uiarrs = {self.ui.m_txt3,self.ui.m_txt4,
    self.ui.m_coinSpr2,self.ui.m_txt5,self.ui.m_txt6}
    self.ui.m_TenTimeButton.m_uiarrs[1]:setString(getLang("140458"))
    self.ui.m_oneTime.m_uiarrs[4]:setString(getLang("140457"))
    self.ui.m_oneTime.m_uiarrs[5]:setString(getLang("111124"))

    self.m_buttonArr = {
    	self.ui.m_oneTime,
    	self.ui.m_TenTimeButton
    }

    self.m_freeComp = utils.getFreeTimeButtonClass().create(self.ui.m_oneTime,
    	tonumber( data.nextFreeTime) / 1000,
    	1,
    	function ( coinNum )
    		--cclog("call hrere %s",coinNum)

    	if self.m_mgrIns:tryPray(coinNum,1,coinNum > 0,"congra") then
    		self:setNafuEnable(false)
    	end
    end)

    self:_setButtonUseCoin(self.ui.m_TenTimeButton,true,1 * 10 )
end

function NaFuCongra:_setButtonUseCoin( btn,isUse,coinNum )
	local _,txt1,spr1 = unpack(btn.m_uiarrs)
	spr1:setVisible(isUse)
	txt1:setString(utils.splitNum(coinNum))
	btn.m_curCoinNum = isUse and coinNum or 0
end

function NaFuCongra:onTouchBegan( x,y )
	if x < 1 and y < 1 then
		return false
	end
	--cclog("NaFuCongra:onTouchBegan %s %s,%s %s",isTouchInside(self.ui.m_bg,x,y),x,y,
		-- debug.traceback())
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function NaFuCongra:onTouchMoved(x, y)

end

function NaFuCongra:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function NaFuCongra:onTenTimeClick(pSender, event)
	if self.m_inTen then
		return
	end

	self.m_inTen = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inTen = false
	end))
	if self.m_mgrIns:tryPray(pSender.m_curCoinNum,10,nil,"congra") then
		self:setNafuEnable(false)
	end
end

function NaFuCongra:onOneTimeClick(pSender, event)
	if self.m_inOne then
		return
	end

	self.m_inOne = true
	pSender:runAction(utils.getDelayAction(1,function (  )
		self.m_inOne = false
	end))
	self.m_freeComp:onClick()
end

function NaFuCongra:onPrayResp( resp )
	if resp then
		if resp.nextFreeTime then
			self.m_freeComp:setTimeStamp(tonumber( resp.nextFreeTime) / 1000)
			-- self:setFreeButton(tonumber( resp.nextFreeTime) / 1000)
		end

		if not table.isNilOrEmpty(resp.itemArray) then

		 	self:refreshUi(resp)
		end
	end
end

function NaFuCongra:getGlowLayer( ts,colorType )
	colorType = colorType or 5
	-- ts = ts or cc.size(100,50)
	ts.width = ts.width
	local tn = cc.Node:create()

	local color = CCCommonUtilsForLua:call("getItemColor", colorType)
	local img = CCLoadSprite:call("createScale9Sprite", "scale9ColorFrame.png")
    local cbf1 = cc.blendFunc(gl.SRC_ALPHA, gl.ONE) --GL_ONE, can't find
    img:setBlendFunc(cbf1)
    img:setColor(color)
    img:setOpacity(200)

    local img_size = img:getContentSize()
    local s_w,s_h = ts.width / img_size.width,ts.height / img_size.height
    img:setScaleX(s_w)
    img:setScaleY(s_h)
    -- img:setPosition(cc.p(-ts.width/2,-ts.height/2))
    -- img:setPreferredSize(ts)
    tn:addChild(img)

    local clipNode = CCClipNode:call("create", ts.width, ts.height)
    clipNode = tolua.cast(clipNode, "cc.Node")
    clipNode:setPosition(cc.p(-ts.width/2,-ts.height/2))

    tn:addChild(clipNode)



    for i = 0, 2 do
	    local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
	    clipNode:addChild(particle)
	    particle:setPosition(cc.p(ts.width/2,ts.height/2))
	    -- particle:setPositionX(-ts.width/2)
	    particle:setContentSize(cc.size(9999, 9999))
	end
    return tn
end

function NaFuCongra:getNumberBg( ts )
	local t_w,t_h = ts.width,ts.height
	-- self.m_isOneReward and 142 or 85, 49
	local layerLeft = cc.LayerColor:create(cc.c4b(36, 62, 104, 176), t_w,t_h)
	layerLeft:setPosition(cc.p(-t_w/2,-t_h/2))
	return layerLeft
end

function NaFuCongra:animateOne( tn )

	local icon = tn

	icon:setVisible(true)
	if icon:getActionByTag(self.m_iconActTag) then
		icon:stopActionByTag(self.m_iconActTag)
	end

    icon:setScale(1.5)
    icon:setOpacity(80)

    local action1_0 = cc.FadeTo:create(0.2, 255)
    local action1_1 = cc.ScaleTo:create(0.2, 0.9)
    local action1_2 = cc.EaseSineIn:create(action1_1)
    local spawn1 = cc.Spawn:create(action1_0, action1_2)

    local action2_0 = cc.ScaleTo:create(0.1, 1)
    local action2_1 = cc.EaseSineIn:create(action2_0)
    local spawn2 = cc.Spawn:create(action2_1)

    local action3_0 = cc.ScaleTo:create(0.01, 1)
    -- local spawn3 = cc.Spawn:create(action3_0)

    -- local function callback()  end
    -- local call = cc.CallFunc:create(callback)

    local sequence = cc.Sequence:create(spawn1, spawn2)
    icon:runAction(sequence)
end

function NaFuCongra:resetTicketIcon(  )
	local r = {
		self.ui.m_coinSpr1,
		self.ui.m_coinSpr2
	}
	local itemId = self.m_mgrIns:getTicketId()
	for i,v in ipairs(r) do
		utils.resetItemIcon(v,itemId)
	end
end

return NaFuCongra