-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:43

local MasterArcherView = class("MasterArcherView", PopupBaseView, utils.getExtendClass("adaptPadClass"),utils.getExtendClass("adaptXSBottomClass"))
local LuaAdController = require("game.controller.LuaAdController").getInstance()
function MasterArcherView:ctor()
end

function MasterArcherView:create(data)
    local view = MasterArcherView.new()
    local flag = CCLoadSprite:call("loadDynamicResourceByName", "MasterShooterFun_face")
    Drequire("game.activity.MasterArcher.MasterArcherView_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function MasterArcherView:onEnter()
	UIComponent:call("showPopupView", 4)
	self:setTitleName(getLang("9900071"))

    registerScriptObserver(self, self.refresh, 'msg.getAdReward.refresh')
    registerScriptObserver(self, self.refresh, "LuaAdController:adsFinishPreload")
end

function MasterArcherView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function MasterArcherView:onExit()
	unregisterScriptObserver(self, 'msg.getAdReward.refresh')
    unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
	if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
    end
end

function MasterArcherView:onCleanup()
	self.m_mgrIns:getShootEvent():remove(self.onShootResp,self)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end


function MasterArcherView:getMaxPossbileNumShow(  )
	return 4
end

function MasterArcherView:disableShoot(  )
	self.ui.m_clickOne:setEnabled(false)
	self.ui.m_clickTen:setEnabled(false)
end

function MasterArcherView:readyToReward( tbl,idx )
	self:refreshShootInfo(idx)
	if tbl.allGroupOver == '1' then
		self:setRewardIocnGray(self.m_allstageRewardIcon,true)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9900137",getLang("9900079")))
	else
		if tbl.overOneGroup == '1' then
			self:setRewardIocnGray(self.m_stageGoods[idx],true)
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9900137",getLang(tostring(9900075 + idx))))
		end
	end
end

function MasterArcherView:onShootResp( tbl )
	self.m_inShoot = false
	self.m_limitMedal = nil
	self.m_data = self.m_mgrIns:getCurrentData()
	local idx = tbl.infoDic and tbl.infoDic.group or 1
	self.m_curShootIdx = idx
	self.m_curShootTbl = tbl
	local shoot_one = tbl.infoDic.num == 1
	local shoot_ten = not shoot_one
	self.m_curShootTen = shoot_ten

	if shoot_one then
		self:readyToReward(tbl,idx)

		local id = tbl.randomResultListStr
		local bazi,bazi_idx = self:_locateId(id)
		if bazi and bazi_idx then
			local medalTxt = table.find(self.m_medalTxt,function ( cur )
				return cur.m_ud == id
			end)

			local txts = {bazi:getChildren()[3],medalTxt}
			for _,txt in ipairs(txts) do
				txt:stopAllActions()
				txt:runAction(cc.Sequence:create(cc.ScaleTo:create(0.1,1.3),cc.ScaleTo:create(0.1,1)))
			end
		end

		-- self:refreshShootInfo(idx)
		-- if tbl.allGroupOver == '1' then
		-- 	self:setRewardIocnGray(self.m_allstageRewardIcon,true)
		-- 	CCCommonUtilsForLua:call("flyHint", "", "", getLang("9900137",getLang("9900079")))
		-- else
		-- 	if tbl.overOneGroup == '1' then
		-- 		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9900137",getLang(tostring(9900075 + shoot_group))))
		-- 	end
		-- end
	end

	self:toggleShooter(shoot_one and "shoot1" or "shoot10")

	if not string.isNilOrEmpty(tbl.randomResultListStr) then
		self:playShootAnima(tbl.randomResultListStr)
	end
	self:refreshTicket()

	if tbl.overOneGroup == '1' or tbl.allGroupOver == '1' then
		self:disableShoot()
	end

	self:refreshTopTotalNum()
end

function MasterArcherView:isRewardOver( rewardGroup )
	local data = self.m_data
	rewardGroup = rewardGroup or 1
	if rewardGroup == 0 then
		return data.allGroupOver == '1'
	else
		return data.shooterGroupArray and data.shooterGroupArray[rewardGroup] and 
		data.shooterGroupArray[rewardGroup].groupOver == '1'
	end
end

function MasterArcherView:setSpriteGray( node, bGray )
	local childTable = node and node:getChildren()
	if not table.isNilOrEmpty(childTable) then 
		for i,v in ipairs(childTable) do
			if tolua.type(v) == "cc.Sprite" then
				CCCommonUtilsForLua:call("setSpriteGray", v, bGray)
			end
		end
	end
end

function MasterArcherView:setRewardIocnGray( node, bGray )
	if not node then
		return
	end
	self:setSpriteGray(node,bGray)
	if node.m_sprNode then
		self:setSpriteGray(node.m_sprNode,bGray)
	end
end

function MasterArcherView:refreshTopTotalNum(  )
	local limitMedal = self:getLimitMedalNum(1)
	for i,v in ipairs(limitMedal) do
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(v[1]))
		local count = tinfo and tinfo:call("getCNT") or 0
		self.ui['m_totalCTxt' .. i]:setString('X' .. count)
	end
end

function MasterArcherView:setTopTotalSpr(  )
	local limitMedal = self:getLimitMedalNum(1)
	for i,v in ipairs(limitMedal) do
		local pic = CCCommonUtilsForLua:call("getIcon", tostring(v[1]))
		local sf = utils.getSafeSpriteFrame(pic,"blankFrame.png")
		self.ui['m_totalSpr' .. i]:setSpriteFrame(sf)
	end
end

function MasterArcherView:initView(data)
	self.m_data = data
	self.m_mgrIns = require("game.activity.MasterArcher.MasterArcherMgr").getInstance()
	self.m_mgrIns:getShootEvent():add(self.onShootResp,self)

	-- local shopMallCtrl = require("game.shop.ShopMallController")
	-- shopMallCtrl.getAfterBuyTicketEvent():add(self.refreshTicket,self)
	registerScriptObserver(self, self.refreshTicket, MSG_TOOL_CHANGE)

	-- local th = self.ui.m_listNode:getContentSize().height
	-- local tw = self.ui.m_listNode:getContentSize().width
	local rewards = {}
	table.insert(rewards,data.allGroupOverRewardId)
	for i,v in ipairs(data.shooterGroupArray) do
		table.insert(rewards,v.groupOverRewardId)
	end
	self:getRewardRequester():startReqIds(rewards)

	local staticTextArr = {
		{self.ui.m_oneTxt,"9900081",""},
		{self.ui.m_tenTxt,"9900081",""},
		{self.ui.m_ownTxt,"9900072"},
		{self.ui.m_allStageTxt,"9900079"},
		-- {self.ui.m_myfudai,"9900043"},
		-- {self.ui.m_pLabelTTF68,"9900043"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	local btns = {
		{self.ui.m_clickOne,"9900082"},
		{self.ui.m_clickTen,"9900083"},
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	self:setAllStageReward()

	self:setSwitch()

	local shooter = self:createShooterSpine()
	self.ui.m_shooter:addChild(shooter)
	self.m_shooterAnima = shooter

	local ipad_offy = -15
	self:adaptForPad(
	{
		{node=self.ui.m_clipNode1,offy=60},
		{node=self.ui.m_sprBg1,offy=ipad_offy},
		{node=self.m_touchGroup,offy=ipad_offy},
		{node=self.ui.m_sprBg2,offy=ipad_offy+5},
		{node=self.ui.m_juanNode,offy=-15},
	}
    )

    self:adaptForXS({{node=self.ui.m_bottomNode,offy=Cocos_iPhoneXBottomSpace}})

    self:moveBottom()

	self.ui.m_nodeAd:setVisible(false)    
    LuaAdController:initAd(AD_TYPE.ACE_SHOOTER)
    LuaAdController:getData({AD_TYPE.ACE_SHOOTER})
    self:refresh()

    self:refreshTicket()
    self:resetTicketIcon()

    self:setTopTotalSpr()
	self:refreshTopTotalNum()
	utils.attachBackFrom(self,self.m_mgrIns:getActId())
    return true
end

function MasterArcherView:refresh(  )
    Dprint("MasterArcherView:refresh")    
    -- 刷新广告
	local _isCanPlay = LuaAdController:isCanPlay(AD_TYPE.ACE_SHOOTER)
	if _isCanPlay then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
		self:updateAd()
		self.m_adSchedule = self:getScheduler():scheduleScriptFunc(function(dt) self:updateAd() end, 1, false)
	end
end

function MasterArcherView:moveBottom(  )
	local p_arr = {self.ui.m_topFlag,self.ui.m_bottomFlag}
	local pos = {}
	for i,v in ipairs(p_arr) do
		local pa = v:getParent()
		local px,py = v:getPosition()
		local wp = pa:convertToWorldSpace(cc.p(px,py))
		local np = self.ui.m_contentNode:convertToNodeSpace(wp)
		table.insert(pos,np)
	end

	local delta_y = pos[1].y - pos[2].y
	if delta_y > 0 then
		self.ui.m_bottomMove:setPositionY(self.ui.m_bottomMove:getPositionY() + delta_y)
	end
end

function MasterArcherView:onFolderClick(pSender, event)
	-- self:refreshCheckBtn(not self.m_isInCheck)
end

function MasterArcherView:onChargeClick(pSender, event)
	-- pSender:setEnabled(false)
 --    local eid = self.m_data.exchangeId
 --    LiBaoController.getInstance():callPayment(eid)
end

function MasterArcherView:delayNextClick( pSender,delayTime )
	delayTime = delayTime or 1
	pSender:setEnabled(false)
	pSender:runAction(utils.getDelayAction(delayTime,function (  )
		if self:canShoot(self.m_curIdx,true) then
			cclog("set true here,,,,")
			pSender:setEnabled(true)
		end
	end))
end

function MasterArcherView:onShoot1(pSender, event)
	self:delayNextClick(pSender)
	self.m_inShoot = true
	if self.m_mgrIns:tryShoot(1,self.m_curIdx) then
		-- self:toggleShooter("shoot1")
	end
	
end

function MasterArcherView:onShoot10(pSender, event)
	self:delayNextClick(pSender)
	self.m_inShoot = true
	if self.m_mgrIns:tryShoot(10,self.m_curIdx) then
		-- self:toggleShooter("shoot10")
	end
end

function MasterArcherView:onShopClick(pSender, event)
	local data = {activityId = self.m_mgrIns:getActId()}
	local view = Drequire("game.activity.MasterArcher.MasterArcherShop"):create(data)
    PopupViewController:addPopupInView(view)
end


function MasterArcherView:onAddClick(pSender, event)
	self.m_mgrIns:showItemGetMethodView()
end

function MasterArcherView:setAllStageReward(  )
	local rid = self.m_data and self.m_data.allGroupOverRewardId
	local backData = self:findRewardBack(rid)
	if backData then
		local a_icon = utils.makeGoodsIcon( backData.value.id,backData.value.num,backData.type )
		self.m_allstageRewardIcon = a_icon
		self.ui.m_allstageReward:addChild(a_icon)
		self:setRewardIocnGray(a_icon,self:isRewardOver(0))
	end
end

function MasterArcherView:findRewardBack( rid )
	local backData = self.m_rewardBack
	if not backData then
		return
	end

	local find_info = table.find(backData,function ( cur )
		return cur.id == rid
	end)

	return find_info and find_info.data and find_info.data[1]
end

function MasterArcherView:setDynTxt( dyMode,v2 )
	dyMode = dyMode or 1
	local dynArr = self.m_dynArr
	if not dynArr then
		dynArr = {
			"9900039",
			"9900040",
			"9900041",
		}
		self.m_dynArr = dynArr
	end
	self.ui.m_dynTxt:setString(getLang(dynArr[dyMode],v2))
end


function MasterArcherView:onClickBtnTip(  )
	-- local params = {}
 --    params.title = getLang("102271") --102271=详情
 --    params.info = getLang("9900046")
 --    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
 --    PopupViewController:addPopupView(view)
end

function MasterArcherView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = {getLang("9900073"),getLang("9900074"),getLang("9900075")}
		local sw = self.ui.nodeccb:getContentSize().width - 30
		local bw = sw / (#names)

		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function MasterArcherView:toggleIdx( idx )
	self.m_curIdx = idx

	local sg = self:getShootConfig(idx)
	if not sg then
		return
	end

	local stageTxt = self.m_stageTxt
	if not stageTxt then
		stageTxt = {"9900076","9900077","9900078"}
		self.m_stageTxt = stageTxt
	end
	self.ui.m_curStageTxt:setString(getLang(stageTxt[idx]))

	self:refreshShootInfo(idx)

	local price = self.m_mgrIns:getShootPrice(idx)
	self:refreshPriceTxt(price)
	self:setGroupReward()
end

function MasterArcherView:canShoot( idx,justValue )
	local flag = true
	repeat
		if self.m_data.allGroupOver == '1' then
			flag = false
			break
		end

		local sg = self:getShootConfig(idx)
		if sg and sg.groupOver == '1' then
			flag = false
			break
		end
	until true

	if not justValue then
		self.ui.m_clickOne:setEnabled(flag)
		self.ui.m_clickTen:setEnabled(flag)
	end

	return flag
end

function MasterArcherView:refreshShootInfo( idx )
	local limitMedal = self:getLimitMedalNum(idx)
	local curMedal = self:getCurMedalNum(idx)
	-- utils.dump(limitMedal,"limitMedal,,,,")
	--utils.dump(curMedal,"curMedal,,,,")
	if not table.isNilOrEmpty(curMedal) then
		local num = #curMedal

		local medalTxt = self.m_medalTxt
		if not medalTxt then
			medalTxt = {}
			local bazi = {}
			local baziTxt = {}
			local medalSpr = {}
			for i=1,4 do
				table.insert(medalTxt,self.ui[string.format("m_med%dTxt",i)])
				table.insert(medalSpr,self.ui[string.format("m_medal%d",i)])
				table.insert(bazi,self.ui[string.format("m_jianba%d",i)])
				table.insert(baziTxt,self.ui[string.format("m_jianbaTxt%d",i)])
			end
			self.m_medalTxt = medalTxt
			self.m_baziTxt = baziTxt
			self.m_medalSpr = medalSpr
			self.m_bazi = bazi
		end

		local posxArr = self:getMedalPosX(num)
		-- --utils.dump(posArr2,"posArr2 is ,,,")
		for i,v in ripairs(self.m_medalSpr) do
			local ti = 5 - i
			local vFlag = num >= ti
			v:setVisible(vFlag)
			self.m_bazi[i]:setVisible(vFlag)
			if vFlag then
				v:setPositionX(posxArr[i])
				-- self.m_bazi[i]:setPosition(posArr2[i])
			end
		end

		-- local curMedal = self:getCurMedalNum(idx)
		for i,v in ipairs(curMedal) do
			local ti = 4 - num + i
			medalTxt[ti]:setString(v and v[2] or '0')
			medalTxt[ti].m_ud = limitMedal[i][1]
			self.m_baziTxt[ti]:setString(limitMedal[i][2])
			self.m_bazi[ti].m_ud = limitMedal[i][1]
		end

		for _,v in ipairs(self.m_bazi) do
			if not v.m_baziAnima then
				local tv = self:createBaziSpine()
				v:addChild(tv)
				tv:setVisible(false)
				v.m_baziAnima = tv
			end
		end
	end

	self:canShoot(idx)
end

function MasterArcherView:refreshPriceTxt( unit_price )
	unit_price = unit_price or 1
	self.ui.m_oneTxt:setString(getLang("9900081",1 * unit_price))
	self.ui.m_tenTxt:setString(getLang("9900081",10 * unit_price))
end

function MasterArcherView:getMedalPosX( medalNum )
	if medalNum == 4 then
		return {257,346,437,537}
	elseif medalNum == 3 then
		return {nil,297,401,507}
	elseif medalNum == 2 then
		return {nil,nil,337,441}
	else
		return {nil,nil,nil,382}
	end
end

function MasterArcherView:getShootConfig( idx )
	local sg = self.m_data and self.m_data.shooterGroupArray and table.find(self.m_data.shooterGroupArray,function ( cur )
		return cur.groupId == tostring(idx)
	end)
	return sg
end

function MasterArcherView:getLimitMedalNum( idx )
	self.m_limitMedal = self.m_limitMedal or {}
	local limitMedal = self.m_limitMedal[idx]
	if not limitMedal and self.m_data and self.m_data.shooterGroupArray then
		local sg = self:getShootConfig(idx)
		if sg then
			if string.isNilOrEmpty(sg.medalIdNumLimitMapStr) then
				limitMedal = string.splitNSep(sg.medalNumMapStr,"|;")
				for i,v in ipairs(limitMedal) do
					v[2] = '0'
				end
			elseif string.isNilOrEmpty(sg.medalNumMapStr) then
				limitMedal = string.splitNSep(sg.medalIdNumLimitMapStr,"|;")
			else
				local t1 = string.splitNSep(sg.medalIdNumLimitMapStr,"|;")
				local t2 = string.splitNSep(sg.medalNumMapStr,"|;")
				for _,v in ipairs(t2) do
					if not table.find(t1,function ( cur )
						return cur[1] == v[1]
					end) then
						table.insertWithSort(t1,{v[1],'0'},function ( f,s )
							return tonumber(f[1]) < tonumber(s[1])
						end)
					end
				end
				limitMedal = t1
			end
			self.m_limitMedal[idx] = limitMedal
		end
	end

	return limitMedal
end

-- function MasterArcherView:getOwnedMedalNum( idx )
-- 	local limit_arr = self:getLimitMedalNum(idx)

-- 	if not self.m_ownedMedal then
-- 		self.m_ownedMedal = {}
-- 	end
-- 	if not self.m_ownedMedal[idx] then
-- 		self.m_ownedMedal[idx] = clone(self:getLimitMedalNum(idx))
-- 		for i,v in ipairs(self.m_ownedMedal[idx]) do
-- 			v[2] = '0'
-- 		end
-- 	end

-- 	local ownedMedal = self.m_ownedMedal[idx]
-- 	if self.m_data and self.m_data.shooterGroupArray then
-- 		local sg = self:getShootConfig(idx)
-- 		if sg and not string.isNilOrEmpty(sg.medalNumMapStr) then
-- 			local r = string.splitNSep(sg.medalNumMapStr,"|;")
-- 			for i,v in ipairs(r) do
-- 				local find_info = table.find(ownedMedal,function ( cur )
-- 					return cur[1] == v[1]
-- 				end)

-- 				if find_info then
-- 					find_info[2] = v[2]
-- 				end
-- 			end
-- 		end
-- 	end

-- 	return ownedMedal
-- end

function MasterArcherView:getCurMedalNum( idx )
	local limit = self:getLimitMedalNum(idx)
	local shoot = self:getShootConfig(idx)
	if limit and shoot then
		local res = clone(limit)
		for i,v in ipairs(res) do
			v[2] = '0'
		end

		if not string.isNilOrEmpty(shoot.medalNumMapStr) then
			local now = string.splitNSep(shoot.medalNumMapStr,"|;")
			for i,v in ipairs(now) do
				local r = table.find(res,function ( cur )
					return cur[1] == v[1]
				end)
				if r then
					r[2] = v[2]
				end
			end
		end
		return res
	end
end

function MasterArcherView:_createSpine( skinname,actname )
	if not skinname then
		return
	end

	local fileUtils = cc.FileUtils:getInstance()
	local wpath = fileUtils:getWritablePath()
	local dpath = wpath .. "dresource/"

	-- skinname = string.gsub(skinname,"_face_face","_face")
	local json = string.format("%sskinparticle/%s.json",dpath,skinname)
	-- dpath .. "skinparticle/battlePassBox.json"
	local atlas = string.format("%ssk_%s.atlas",dpath,skinname)
	-- dpath .. "sk_battlePassBox_face.atlas"
	if fileUtils:isFileExist(json) and fileUtils:isFileExist(atlas) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            if actname then
	            animationObj:setAnimation(0, actname, true) --初始状态都是待机
	        end
			-- node:addChild(animationObj)

			return animationObj
		end
	else
		-- cclog("no flag spine file %s",skinname)
	end
end

function MasterArcherView:createShooterSpine(  )
	local skinname,actname = "MasterArcher_face","dj"
	return self:_createSpine(skinname,actname)
end

function MasterArcherView:createBaziSpine(  )
	local skinname,actname = "MasterArcher1_face","animation"
	return self:_createSpine(skinname)
end

function MasterArcherView:toggleShooter( anima )
	local animationObj = self.m_shooterAnima
	if anima == "idle" then
		animationObj:setAnimation(0, "dj", true)
	elseif anima == "shoot1" then
		animationObj:setAnimation(0, "gj01", false)
	elseif anima == "shoot10" then
		animationObj:setAnimation(0, "gj02", false)
		-- local act10_tag = 101
		-- if self:getActionByTag(act10_tag) then
		-- 	self:stopActionByTag(act10_tag)
		-- end

		-- local t_act = {}
		-- local max_act_count = 5
		-- local delayTime = 2
		-- for i=1,max_act_count do
		-- 	table.insert(t_act,cc.CallFunc:create(function (  )
		-- 		animationObj:setAnimation(0, "gj02", false)		
		-- 	end))

		-- 	if i < max_act_count then
		-- 		table.insert(t_act,cc.DelayTime:create(delayTime))
		-- 	end
		-- end

		-- local act = cc.Sequence:create(t_act)
		-- act:setTag(act10_tag)
		-- self:runAction(act)
		
	end
end

function MasterArcherView:_makeMedalSprToCount( bazi,medalPic,count )
	local t_arr = bazi.m_flyArr
	if not t_arr then
		t_arr = {}
		bazi.m_flyArr = t_arr
	end

	local delta = count - #t_arr
	for i=1,delta do
		local sf = utils.getSafeSprite(medalPic,"blankFrame.png")
		bazi:addChild(sf)
		sf:setVisible(false)
		sf:setScale(0.4)
		table.insert(t_arr,sf)
	end

	local r = {}
	for i=1,count do
		table.insert(r,t_arr[i])
	end
	return r
end

function MasterArcherView:_locateId( id )
	local find_info,i = table.find(self.m_bazi,function ( cur )
		return cur.m_ud == id
	end)

	return find_info,i
end

function MasterArcherView:_playShootAnima( id,count )
	local bazi,bazi_idx = self:_locateId(id)
	if bazi and bazi_idx then
		local medalTxt = table.find(self.m_medalTxt,function ( cur )
			return cur.m_ud == id
		end)
		local medalPic = self:getMedalPic(bazi_idx)
		local t_arr = self:_makeMedalSprToCount(bazi,medalPic,count)

		bazi:stopAllActions()
		local seqs = {}
		local t_len = #t_arr
		for i,v in ipairs(t_arr) do
			v:stopAllActions()
			v:setPosition(cc.p(0,0))
			table.insert(seqs,cc.CallFunc:create(function (  )
				local baziAnima = bazi.m_baziAnima
				if baziAnima then
					baziAnima:setVisible(true)
					baziAnima:setAnimation(0, "animation", false)
				end

				if self.m_curShootTen then
					self.m_ten_counter = self.m_ten_counter + 1
					cclog("self.m_ten_counter is %s,%s",self.m_ten_counter,self.m_ten_tottal)
					if self.m_ten_counter == self.m_ten_tottal then
						self.m_curShootTen = nil
						self.m_ten_counter = 0
						self.m_ten_tottal = 0
						self:readyToReward(self.m_curShootTbl,self.m_curShootIdx)
					else
						self:makeTxtInc(bazi:getChildren()[3],-1)
						self:makeTxtInc(medalTxt,1)
					end
				end

				v:runAction(cc.Sequence:create(cc.Show:create(),cc.MoveTo:create(0.6,cc.p(0,100)),cc.Hide:create()))
			end))
			if i < t_len then
				table.insert(seqs,cc.DelayTime:create(0.3))
			end
		end

		bazi:runAction(cc.Sequence:create(seqs))

	end
end

function MasterArcherView:makeTxtInc( txt,delta )
	delta = delta or 1
	local old_str = txt:getString()
	local now_str = tostring((tonumber(old_str or '0') or 0) + delta)
	txt:stopAllActions()
	txt:runAction(cc.Sequence:create(cc.ScaleTo:create(0.1,1.3),cc.CallFunc:create(function (  )
		txt:setString(now_str)	
	end),cc.ScaleTo:create(0.1,1)))
end

function MasterArcherView:getMedalPic( medalIdx )
	local medalPic = self.m_medalPic
	if not medalPic then
		medalPic = {"ma_sh_04.png","ma_sh_05.png","ma_sh_06.png","ma_sh_03.png"}
		self.m_medalPic = medalPic
	end
	return medalPic[medalIdx]
end

function MasterArcherView:playShootAnima( shoot_str )
	local s_arr = string.split(shoot_str,";")
	local r = {}
	for i,v in ipairs(s_arr) do
		r[v] = (r[v] or 0) + 1
	end

	if self.m_curShootTen then
		self.m_ten_counter = 0
		self.m_ten_tottal = #s_arr
	end

	for k,v in pairs(r) do
		self:_playShootAnima(k,v)
	end
end

function MasterArcherView:getRewardRequester(  )
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function MasterArcherView:onGetRewardDetailBack( data,fromType )
	self.m_rewardBack = data
	self:setAllStageReward()

	--utils.dump(data,"onGetRewardDetailBack,,,")

	
	self.m_stageGoods = self.m_stageGoods or {}

	local group_id = {}
	for i,v in ipairs(self.m_data.shooterGroupArray) do
		table.insert(group_id,v.groupOverRewardId)
	end



	for i,v in ipairs(group_id) do
		local stageGoods = self.m_stageGoods[i]
		if not stageGoods then

			local backData = self:findRewardBack(v)
			if backData then
				stageGoods = utils.makeGoodsIcon( backData.value.id,backData.value.num,backData.type )
				self.ui.m_stageReward:addChild(stageGoods)
				self.m_stageGoods[i] = stageGoods
			end
		end
	end

	self:setGroupReward()
end

function MasterArcherView:setGroupReward(  )
	self.m_stageGoods = self.m_stageGoods or {}
	local idx = self.m_curIdx
	if idx then
		for i=1,3 do
			local vFlag = i == idx
			local _ = self.m_stageGoods[i] and self.m_stageGoods[i]:setVisible(vFlag)
			if vFlag then
				if self.m_stageGoods[i] then
					self:setRewardIocnGray(self.m_stageGoods[i],self:isRewardOver(i))
				end
			end
		end
	end
end

function MasterArcherView:refreshTicket(  )
	local itemId = self.m_mgrIns:getTicketId()
	local _,info = utils.getItemNameByItemId(itemId)
	self.ui.m_juantxt:setDimensions(0,20)
	self.ui.m_juantxt:setString(CC_CMDITOA(info and info:call("getCNT") or 0))
	local ts = self.ui.m_juantxt:getContentSize()
	self.ui.m_addBtn:setPositionX(self.ui.m_juanSpr:getPositionX() + ts.width + 50)
	self.ui.m_nodeAd:setPositionX(self.ui.m_juanSpr:getPositionX() + ts.width + 110)
end

function MasterArcherView:resetTicketIcon(  )
	local r = {
		-- self.ui.m_coinSpr1,
		-- self.ui.m_coinSpr2,
		self.ui.m_juanSpr
	}
	local itemId = self.m_mgrIns:getTicketId()
	for i,v in ipairs(r) do
		utils.resetItemIcon(v,itemId)
	end
end

-- 更新广告倒计时
function MasterArcherView:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()
    local adInfo = LuaAdController:getDataByTypes(AD_TYPE.ACE_SHOOTER)
	if adInfo and adInfo.open > 0 and adInfo.cur < adInfo.max then
		self.ui.m_nodeAd:setVisible(true)
		-- self.ui.m_btnAd:setEnabled(_offset <= 0)
		if _offset > 0 then
			self.ui.m_labelAd:setString(format_time(_offset))
		else
			self.ui.m_labelAd:setString(string.format('%d/%d', adInfo.max - adInfo.cur, adInfo.max))
		end
	else
		self.ui.m_nodeAd:setVisible(false)
	end

	if self.ui.m_nodeAd:isVisible() == false then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
	end
end

--播放视频广告
function MasterArcherView:onClickBtnAd()
    local adInfo = LuaAdController:getDataByTypes(AD_TYPE.ACE_SHOOTER)
    local info = { 
		type = AD_TYPE.ACE_SHOOTER,
		rewardId = LuaAdController:getCurRewardId(adInfo), 
		curTime = adInfo.cur, 
		maxTime = adInfo.max, 
		nextAdStamp = LuaAdController:getNextAdStamp()
	}
    local view = Drequire("game.CommonPopup.ADRwdShowView"):create(info)
    PopupViewController:addPopupView(view)
end

return MasterArcherView