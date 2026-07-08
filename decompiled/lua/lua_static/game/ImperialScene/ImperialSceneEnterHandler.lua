-- 内城 onLuaEnter 的处理

local ImperialSceneEnterHandler = {}
local onEnterLuaHandler = ImperialSceneEnterHandler
local ImperialScenePosManager = require("game.ImperialScene.ImperialScenePosManager")

onEnterLuaHandler["429000"] = function ( self )
	if isCrossServerNow() then
		return
	end
	local actId = "57403"
	self.m_429000_cnt = self.m_429000_cnt or 3
	local act_open = ActivityController.getInstance():isActivityOpen(actId)
	if not act_open and self.m_429000_cnt > 0 then
		self.m_429000_cnt = self.m_429000_cnt - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler["429000"](self)
		end))

		return
	end

	if CCCommonUtilsForLua:isFunOpenByKey("enhance_carnival_entry") and act_open then
		local obj = ActivityController:call("getActObj", actId)
        if obj then
        	-- prepare res
            obj:getIconFrame()
        end

		local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("BlackSmithBubble"))
		local tn = cc.Node:create()
		self:tryAddNodeOnupBuild(429000,tn,429000,ox,oy)


		local px,py = tn:getPosition()
		tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
		-- btn 
		local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
		btn:setPreferredSize(cc.size(100, 100))
		btn:addHandleOfControlEvent(function ( pSender )
			if SceneController:call("isHFViewPortModel") then
				return
			end
			pSender:setTouchEnabled(false)
			pSender:runAction(utils.getDelayAction(0.5,function (  )
				pSender:setTouchEnabled(true)
			end))
			ActivityController.getInstance():shouActUIById(actId)
		end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

		tn:addChild(btn)
		btn:setSwallowsTouches(false)

		-- bg
		local bg = CCLoadSprite:createSprite("bnt_02.png")
		tn:addChild(bg)

		-- icon
		local icon = CCLoadSprite:createSprite("activity_57403_list_cell_head_new.png")
		icon:setScale(0.6)
		tn:addChild(icon)
	end
end

onEnterLuaHandler["9990500"] = function ( self )
    local dragonBagShopRedQuery = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance():getRedQuery()
	if isCrossServerNow() then
		return
	end

	local tn = self:getChildByName("m_dragonCaveGlow")
	local bubbleRoot = cc.Node:create()
	local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("DragonSoulChaserBubble"))
	self:tryAddNodeOnupBuildByPos(cc.p(ox,oy),bubbleRoot,9990500)
	bubbleRoot:setLocalZOrder(2111)

	local actId = "57420"
	self.m_9990500_cnt = self.m_9990500_cnt or 30
	local act_open,leftTime = ActivityController.getInstance():isActivityOpenWithTime(actId)
	act_open = act_open and 
	(not not CCLoadSprite:call("loadDynamicResourceByName", "DragonCave_V2_face")) and CCLoadSprite:call("loadResource", "cave_v2_03.png")
	if not dragonBagShopRedQuery:checkHaveRedDots() and not act_open and self.m_9990500_cnt > 0 then
		self.m_9990500_cnt = self.m_9990500_cnt - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler["9990500"](self)
		end))

		return
	end

	if isCrossServerNow() then
		return
	end
    
	if isFunOpenByKey("onNostalgicDragon") then
		local v_mainCityLv = FunBuildController:call("getMainCityLv")
		if v_mainCityLv < 15 then 
			return 
		end 
	end 
	local bubbleTbl = {}
	if CCCommonUtilsForLua:isFunOpenByKey("activity_dragon_treasure_task_entry") and act_open then
		local dragonTreasureBubble = cc.Node:create()
		bubbleRoot:addChild(dragonTreasureBubble)

		local px,py = dragonTreasureBubble:getPosition()
		dragonTreasureBubble:runAction(utils.getUpDownAction(px,py + 25,py,1))

		local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
        btn:setPreferredSize(cc.size(100, 100))
        btn:addHandleOfControlEvent(function ( pSender )
			if SceneController:call("isHFViewPortModel") then
				return
			end
        	pSender:setTouchEnabled(false)
        	pSender:runAction(utils.getDelayAction(0.5,function (  )
        		pSender:setTouchEnabled(true)
        	end))
			ActivityController.getInstance():shouActUIById(actId)
			LogController:sendUserBehaviorEvent("building", 3, "dragonCave", "bubble", "dragonSoul")
        end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

        dragonTreasureBubble:addChild(btn)
		btn:setSwallowsTouches(false)

        -- bg
		local bg = CCLoadSprite:createSprite("bnt_02.png")
		dragonTreasureBubble:addChild(bg)

		-- icon
		local icon = CCLoadSprite:createSprite("cave_v2_03.png")
		dragonTreasureBubble:addChild(icon)

		table.insert(bubbleTbl, dragonTreasureBubble)
		if leftTime < 15 * 60 then
			self:runAction(utils.getDelayAction(leftTime,function (  )
				local idx = table.findVar(dragonTreasureBubble)
				if idx then
					table.remove(bubbleTbl, idx)
				end
			end))
		end
	end

	if dragonBagShopRedQuery:checkHaveRedDots() then
		CCLoadSprite:call("loadDynamicResourceByName", "goods")
		local dragonBagShopBubble = cc.Node:create()
		bubbleRoot:addChild(dragonBagShopBubble)

		local px,py = dragonBagShopBubble:getPosition()
		dragonBagShopBubble:runAction(utils.getUpDownAction(px,py + 25,py,1))

		local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
        btn:setPreferredSize(cc.size(100, 100))
        btn:addHandleOfControlEvent(function ( pSender )
			if SceneController:call("isHFViewPortModel") then
				return
			end
			SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
        	pSender:setTouchEnabled(false)
        	pSender:runAction(utils.getDelayAction(0.5,function (  )
        		pSender:setTouchEnabled(true)
        	end))
			DragonManager.openDragonBag(2)
        end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

        dragonBagShopBubble:addChild(btn)
		btn:setSwallowsTouches(false)

        -- bg
		local bg = CCLoadSprite:createSprite("but_03.png")
		dragonBagShopBubble:addChild(bg)

		-- icon
		local icon = CCLoadSprite:createSprite("icon_dragonbagshop.png")
		icon:setPosition(ccp(-10,20))
		icon:setScale(1.5)
		dragonBagShopBubble:addChild(icon)

		table.insert(bubbleTbl, dragonBagShopBubble)
	end

	if bubbleTbl and #bubbleTbl > 1 then
		local delayTime = 16
		local curIdx = 1
		local function changeIcon()
			bubbleTbl[curIdx]:setVisible(false)
			curIdx = curIdx == #bubbleTbl and 1 or curIdx + 1
			bubbleTbl[curIdx]:setVisible(true)
		end

		local delay = cc.DelayTime:create(delayTime)
		local func = cc.CallFunc:create(changeIcon)
		local seq = cc.Sequence:create(delay, func)
		local forever = cc.RepeatForever:create(seq)
		tn:stopAllActions()
		tn:runAction(forever)
	end
end

onEnterLuaHandler['preloadDyRes'] = function ( self )
	self:runAction(utils.getDelayAction(1,function (  )
		local res_tbl = {
			"dragonCave",
			"dragonCave1",
			"ImpeiralBubble_face"
		}
		for _,v in ipairs(res_tbl) do
			CCLoadSprite:call("loadDynamicResourceByName", v)
		end
	end))
end

onEnterLuaHandler["402000"] = function ( self )
	if not require("game.activity.KingBiography.KingBiographyController").isOpen() then
		return 
	end
	local newTag = 4020001
	-- 先创建node信息，用于挂载判断函数
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	local kingBiogNode = touchLayer:getChildByTag(newTag)
	if kingBiogNode == nil then
		kingBiogNode = cc.Node:create()
		self:tryAddNodeOnupBuild(402000,kingBiogNode,newTag)
	else
		kingBiogNode:stopAllActions()
	end

	local function deleyRunAction()
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    local allianceInfo = playerInfo:getProperty("allianceInfo")	
		if nil == allianceInfo then
			return
		end
		local helpcount = allianceInfo:getProperty("helpcount")
		if helpcount > 0 then
			return
		end

		local tn = kingBiogNode:getChildByTag(100)
		local rpCnt = require("game.activity.KingBiography.KingBiographyController"):getInstance():getTotalRedPointCount()
		if rpCnt > 0 then
			if tn == nil then
				tn = cc.Node:create()
				local posX = -10
				local _raceType = CCCommonUtilsForLua:call("RACETYPE")
				if _raceType == RACE_TYPE_ARAB then
					posX = -34
				end
				tn:setPosition(posX, 40)
				local px,py = tn:getPosition()
				tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
				-- btn 
				local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
				btn:setPreferredSize(cc.size(100, 100))
				btn:addHandleOfControlEvent(function ( pSender )
					if SceneController:call("isHFViewPortModel") then
						return
					end
					SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
					pSender:setTouchEnabled(false)
					pSender:runAction(utils.getDelayAction(0.5,function (  )
						pSender:setTouchEnabled(true)
					end))
					tn:setVisible(false)
					local view = Drequire("game.activity.KingBiography.KingBiographyView"):create()
		            if view then
		                PopupViewController:call("addPopupInView", view)
		            end

				end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

				tn:addChild(btn)
				btn:setSwallowsTouches(false)

				-- bg
				local bg = CCLoadSprite:createSprite("bnt_02.png")
				tn:addChild(bg)

				-- icon
				local icon = CCLoadSprite:createSprite("Icon_biography_mainUI.png")
				icon:setScale(0.8)
				tn:addChild(icon)

				kingBiogNode:addChild(tn)
				tn:setTag(100)
			end
			tn:setVisible(true)
		else
			if tn then
				tn:setVisible(false)
			end
		end
	end

	kingBiogNode:runAction(utils.getDelayAction(300, deleyRunAction))
	deleyRunAction()
end

onEnterLuaHandler['requestQijishi'] = function ( self )
	self:runAction(utils.getDelayAction(1,function (  )
		local mgrIns = require("game.LiBao.MonthCard.MonthCardController").getInstance()
		if mgrIns:_isReturnPerIsOpen() then
			mgrIns:getSpecialMonthCmdInfo()
		end
	end))
end

-- 银行气泡
onEnterLuaHandler["438000"] = function ( self )
	if not CCCommonUtilsForLua:isFunOpenByKey("bank_finance_open") then
		return 
	end
	local newTag = 438001
	-- 先创建node信息，用于挂载判断函数
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	local bankTipsNode = touchLayer:getChildByTag(newTag)
	if bankTipsNode == nil then
		bankTipsNode = cc.Node:create()
		self:tryAddNodeOnupBuild(438000,bankTipsNode,newTag)
	else
		bankTipsNode:stopAllActions()
	end

	local function deleyRunAction()
		local show_finance_tips = checkBankFinanceTips() 

		local tn = bankTipsNode:getChildByTag(100)
		if show_finance_tips then
			if tn == nil then
				tn = cc.Node:create()
				tn:setPosition(200, 120) -- lua这边获取不到建筑图像大小，暂时写固定值
				local px,py = tn:getPosition()
				tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
				-- btn 
				local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
				btn:setPreferredSize(cc.size(100, 100))
				btn:addHandleOfControlEvent(function ( pSender )
					if SceneController:call("isHFViewPortModel") then
						return
					end
					pSender:setTouchEnabled(false)
					pSender:runAction(utils.getDelayAction(0.5,function (  )
						pSender:setTouchEnabled(true)
					end))
					-- tn:setVisible(false)
					require("game.Bank_new.BankController"):getInstance():openBankFinanceView(1) -- bag

				end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

				tn:addChild(btn)
				btn:setSwallowsTouches(false)

				-- bg
				local bg = CCLoadSprite:createSprite("bnt_02.png")
				tn:addChild(bg)

				-- icon
				local icon = CCLoadSprite:createSprite("item676.png") -- icon_bank_finance.png
				icon:setScale(0.8)
				tn:addChild(icon)

				bankTipsNode:addChild(tn)
				tn:setTag(100)
			end

			if checkBankTips() then
				local scene = ImperialScene:call("getInstance")
				if scene then
					scene:call("setNeedRefreshBankIconTips", 0)
				end
			end
			tn:setVisible(true)

		else
			if tn then
				tn:setVisible(false)
			end
		end
	end

	bankTipsNode:runAction(cc.RepeatForever:create(utils.getDelayAction(30, deleyRunAction)))
	deleyRunAction()
end

onEnterLuaHandler['PushNoticeCheck'] = function ( self )
	require("game.flyHint.PushNoticeMgr").getInstance():initCheck()
end

-- 新版皮肤商城图标显示在旅行商人头上
onEnterLuaHandler["9990008"] = function ( self )
	if isFunOpenByKey('formation_train_auction_icon') then
		return
	end
	if isFunOpenByKey('travel_trader_icon') then
		return
	end
	local build_id = 9990008
	local build_id_str = tostring(build_id)
	local check_key = string.format("m_%d_cnt",build_id)
	self[check_key] = self[check_key] or 30
	
	local check_shopv1_func = nil
	check_shopv1_func = function (  )
		local showV1Ins = require("game.LiBao.AvatarShop.AvatarShopV1Mgr").getInstance()
		return showV1Ins:isOpen()
	end

	local create_shopv1_func = nil
	local create_ftauction_func = nil

	local bubbleIcon = utils.getExtendClass("bubbleIcon",true):create({
		{check_open_func=check_shopv1_func},
		{check_open_func=function ( ... )
			-- 拍卖行
			return isFunOpenByKey('formation_train_auction') 
		end}
	})
	self:addChild(bubbleIcon)

	local buildNode = self:call("getNodeById",build_id)
	local act_open = bubbleIcon:isAnyConditionOK()
	if (not buildNode or not act_open) and self[check_key] > 0  then
		self[check_key] = self[check_key] - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler[build_id_str](self)
		end))

		return
	end

	if not buildNode then
		return
	end

	if act_open then
		create_shopv1_func = function (  )
			local newTag = 99900081
			CCLoadSprite:call("loadDynamicResourceByName", "AvatarShopV1_face")
			local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("MerchanteBubble"))
			local tn = cc.Node:create()
			local buildNode = self:tryAddNodeOnupBuild(build_id,tn,newTag,ox,oy,5)

			local px,py = tn:getPosition()
			tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
			-- btn 
			local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
			btn:setPreferredSize(cc.size(100, 100))
			btn:addHandleOfControlEvent(function ( pSender )
				if SceneController:call("isHFViewPortModel") then
					return
				end
				if utils.delayClickBtn(pSender,0.5) then
					return
				end
				local showV1Ins = require("game.LiBao.AvatarShop.AvatarShopV1Mgr").getInstance()
				showV1Ins:showMainView()
			end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

			tn:addChild(btn)
			btn:setSwallowsTouches(false)

			-- bg

			-- icon
			local icon = utils.getSafeSprite( 'AvatarShopV1_09.png', "cityskin_status.png" )
			icon:setScale( 1.2 )
			tn:addChild(icon)
			return tn,buildNode
		end

		create_ftauction_func = function (  )
			-- 阵法拍卖行
			local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("MerchanteBubble"))
			local root = cc.Node:create()
			local buildNode = self:tryAddNodeOnupBuild(build_id,root,build_id,ox,oy,5)

			CCLoadSprite:call('loadDynamicResourceByName', "FormationTrainAuct_face");
		    local fSprBg = CCLoadSprite:call('createScale9Sprite', "bnt_02.png"); --替换背景
		    fSprBg:setPreferredSize(CCSizeMake(100, 100))
		    root:addChild(fSprBg)
		    local fSpr =CCLoadSprite:call('createSprite', 'ftAuct_btnIcon.png')
		    root:addChild(fSpr)
		    local px,py = root:getPosition()
			root:runAction(utils.getUpDownAction(px,py + 25,py,1))
			local  btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
		    btn:setPreferredSize(CCSize(100, 100))
		    btn:setAnchorPoint(ccp(0.5, 0.5))
		    btn:setTouchPriority(4)
		    root:addChild(btn)
		    btn:setSwallowsTouches(false)
		    btn:addHandleOfControlEvent(function(...) 
				if SceneController:call("isHFViewPortModel") then
					return
				end
		    	local FTAuctionView = Drequire('game.formationTrain.auction.FTAuctionView')
			    local view = FTAuctionView:create()
			    PopupViewController:addPopupInView(view, false)
		    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
		    return root, buildNode
		end

		bubbleIcon:setCreateFunc(create_shopv1_func,1)
		bubbleIcon:setCreateFunc(create_ftauction_func,2)
		buildNode = bubbleIcon:tryCreateIcons()

		local signLayer = self:getSignLayer()
		if signLayer then
			local find_func
			find_func = function (  )
				local all_txt_node = {}
				for _,v in ipairs(signLayer:getChildren(  )) do
					if v.getLocalZOrder and v:getLocalZOrder() == 100000000 then
						table.insert(all_txt_node,v)
					end
				end

				local bx,by = buildNode:getPosition(  )
				local find_txt
				for _,v in ipairs(all_txt_node) do
					local tx,ty = v:getPosition(  )
					local dx,dy = tx - bx,ty - by
					if (dx > 0 and dx <= 150) and (dy > 0 and dy <= 120) then
						find_txt = v
						break
					end
				end
				return find_txt
			end

			local act_tag = build_id
			local tact = cc.Repeat:create(cc.Sequence:create(cc.CallFunc:create(function (  )
				local find_txt = find_func()
				if find_txt then
					self:stopActionByTag(act_tag)
					local tact2 = cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(function (  )
						local vis = find_txt:isVisible(  )
						bubbleIcon:setShow( not vis )
					end),cc.DelayTime:create(0.1)))
					tact2:setTag(act_tag+1)
					self:runAction(tact2)
				end
			end),cc.DelayTime:create(1)),20)
			tact:setTag(act_tag)
			self:runAction(tact)
		end
	end
end

--阵法拍卖行/履行商人 单独显示的图标
onEnterLuaHandler["99900081"] = function ( self )
	local state = 0
	if isFunOpenByKey('formation_train_auction_icon') then
		state = 1--阵法拍卖行
	end
	if isFunOpenByKey('travel_trader_icon') then
		state = 2--旅行商人
	end
	if state == 0 then
		return
	end
	local build_id = 9990008
	local build_tag = 99900081
	local build_id_str = tostring(build_tag)
	if isFunOpenByKey("special_building_unlock") then
		local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","special_building",tostring(build_id),"open"))
		if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
			return
		end
	end

	local check_key = string.format("m_%d_cnt",build_tag)
	self[check_key] = self[check_key] or 30
	local buildNode = self:call("getNodeById",build_id)
	if (not buildNode ) and self[check_key] > 0  then
		self[check_key] = self[check_key] - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler[build_id_str](self)
		end))
		return
	end
	local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("MerchanteBubble"))
	local root = cc.Node:create()
	local buildNode = self:tryAddNodeOnupBuild(build_id,root,build_tag,ox,oy,5)
	if not buildNode then
		return
	end

	CCLoadSprite:call('loadDynamicResourceByName', "FormationTrainAuct_face");
    local fSprBg = CCLoadSprite:call('createScale9Sprite', "bnt_02.png"); --替换背景
    fSprBg:setPreferredSize(CCSizeMake(100, 100))
	root:addChild(fSprBg)
	local fSprName = (state == 2 and 'icon_merchante_rukou.png' or 'ftAuct_btnIcon.png')
    local fSpr = CCLoadSprite:call('createSprite', fSprName)
    root:addChild(fSpr)
    local px,py = root:getPosition()
	root:runAction(utils.getUpDownAction(px,py + 25,py,1))
	local  btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
    btn:setPreferredSize(CCSize(100, 100))
    btn:setAnchorPoint(ccp(0.5, 0.5))
    btn:setTouchPriority(4)
    root:addChild(btn)
    btn:setSwallowsTouches(false)
    btn:addHandleOfControlEvent(function(...) 
		if SceneController:call("isHFViewPortModel") then
			return
		end
		SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    	if state == 1 then
	    	local FTAuctionView = Drequire('game.formationTrain.auction.FTAuctionView')
		    local view = FTAuctionView:create()
			PopupViewController:addPopupInView(view, false)
		    LogController:sendUserBehaviorEvent("building", 3, "99900081", "bubble", "auction")
		elseif state == 2 then
			local view = Drequire("game.CommonPopup.Merchant.NewMerchant.NewMerchantView"):create()
    		PopupViewController:addPopupInView(view)
		    LogController:sendUserBehaviorEvent("building", 3, "99900081", "bubble", "merchant")
		end
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    --隐藏其它的
    local signLayer = self:getSignLayer()
	if signLayer then
		local find_func = function (  )
			local all_txt_node = {}
			for _,v in ipairs(signLayer:getChildren(  )) do
				if v.getLocalZOrder and v:getLocalZOrder() == 100000000 then
					table.insert(all_txt_node,v)
				end
			end

			local bx,by = buildNode:getPosition(  )
			local find_txt
			for _,v in ipairs(all_txt_node) do
				local tx,ty = v:getPosition(  )
				local dx,dy = tx - bx,ty - by
				if (dx > 0 and dx <= 150) and (dy > 0 and dy <= 120) then
					find_txt = v
					break
				end
			end
			return find_txt
		end

		local find_txt = find_func()
		local tact = cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(function (  )
			if find_txt then
				find_txt:setVisible(false)
			end
		end),cc.DelayTime:create(0.1)))
		self:runAction(tact)
	end
end


local shipBubble = "new_subscribe"
-- 订阅图标显示在码头上面
onEnterLuaHandler["9990009"] = function ( self )
	local subcribeMgr = require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance()
	local subcribeOpen = subcribeMgr:isSubscribeOpen()
	local nightcityOpen = NightCityController.getInstance():isOpen()
	local mapleStoryOpen = require("game.activity.MapleStory.ActivityMapleStoryCtl"):getInstance():isOpen()
	local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
 --if not CCCommonUtilsForLua:isFunOpenByKey("subscribe") 
   local  new_navigation_open = CCCommonUtilsForLua:isFunOpenByKey("new_navigation_open")
    local  isNavigation = function()
		if not new_navigation_open then 
			return false
		end 
        
    	if NewNavigationCtl:getIsViewRerwardDubble() then
			return true
		end 

		if  FunBuildController:call("getInstance"):call("checkSpeBuildLock", SPE_BUILD_CARGO) then
			return false
		end 
         
		
		return  PortActController:call("isCanRwd")
	end 
	if subcribeOpen or nightcityOpen or mapleStoryOpen or new_navigation_open then
		local xmlData = CCCommonUtilsForLua:getGroupByKey("bubble_popup_time")
		local bubbleData = {}

		for _, data in pairs(xmlData) do
			if data.function_name == "new_subscribe" and subcribeOpen then
				table.insert(bubbleData, data)
			elseif data.function_name == "night_city" and nightcityOpen then
				table.insert(bubbleData, data)
			elseif data.function_name == "maple_story" and mapleStoryOpen then
				table.insert(bubbleData, data)
			end
		end

		local bubbleCnt = #bubbleData
		if bubbleCnt > 0 then
			if bubbleCnt > 1 then
				local function sortByOrder(bubble1, bubble2) 
					return atoi(bubble1.order) < atoi(bubble2.order)
				end
				table.sort(bubbleData, sortByOrder)
				for i = 2, bubbleCnt do
					bubbleData[i].duration_time = atoi(bubbleData[i].duration_time) + atoi(bubbleData[i - 1].duration_time)
				end
			end

			local build_id = 9990009
			local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("ShipBubble"))
			local tn = cc.Node:create()
			self:tryAddNodeOnupBuildByPos(cc.p(ox,oy),tn,build_id)
			tn:setLocalZOrder(2110)
			local px,py = tn:getPosition()
			tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
			-- btn 
			local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
			btn:setPreferredSize(cc.size(100, 100))
			btn:addHandleOfControlEvent(function ( pSender )
				if SceneController:call("isHFViewPortModel") then
					return
				end
				SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
				pSender:setTouchEnabled(false)
				pSender:runAction(utils.getDelayAction(0.5,function (  )
					pSender:setTouchEnabled(true)
				end))

				if shipBubble == "new_subscribe" then
					subcribeMgr:OpenView()
				elseif shipBubble == "night_city" then
					NightCityController.getInstance():gotoScene()
				elseif shipBubble == "maple_story" then
					local view = Drequire("game.activity.MapleStory.ActivityMapleStoryMainView"):create()
                    if view ~= nil then
                        PopupViewController:addPopupInView(view)
                    end
				elseif shipBubble == "new_navigation" then
					if not require("game.ImperialScene.ImperialSceneZoneUnlockManager").getInstance():isOpen("52121004") then
						return
					end
					local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
					  NewNavigationCtl:showPopView(1)
					-- local view = Drequire("game.CommonPopup.CargoRewardDialog"):create()
					-- PopupViewController:addPopupView(view)
				end
			end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
			tn:addChild(btn)
			tn:setVisible(false)
			btn:setSwallowsTouches(false)
			-- bg
			local bg = CCLoadSprite:createSprite("but_03.png")
			tn:addChild(bg)

			for _, data in ipairs(bubbleData) do
				local icon = string.format("%s.png", data.icon)
				local iconSp = CCLoadSprite:createSprite(icon)
				tn:addChild(iconSp)
				data.icon = iconSp
			end
			
			CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
			local icon = string.format("%s.png","icon_navigation_rukou")
			local icon_cargoOk = CCLoadSprite:createSprite(icon)
			tn:addChild(icon_cargoOk)
			icon_cargoOk:setName("icon_navigation_rukou")
			icon_cargoOk:setVisible(false)
            
            CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
			local icon = string.format("%s.png","seaTrade_icon")
			local icon_cargoOk1 = CCLoadSprite:createSprite(icon)
			tn:addChild(icon_cargoOk1)
			icon_cargoOk1:setPositionY(10)
			icon_cargoOk1:setScale(0.6)
			icon_cargoOk1:setName("icon_navigation_rukou1")
			icon_cargoOk1:setVisible(false)

			local intervalTime = atoi(bubbleData[#bubbleData].duration_time)
			local startTime = getTimeStamp()
			local act_tag = build_id
			local tact = cc.Sequence:create(cc.DelayTime:create(16), cc.CallFunc:create(function (  )
				self:stopActionByTag(act_tag)
				local tact2 = cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(function (  )
					shipBubble = "null"
                    icon_cargoOk:setVisible(false)
					if isNavigation() then
						shipBubble = "new_navigation"
						for _, data in ipairs(bubbleData) do
							data.icon:setVisible(false)
						end
						icon_cargoOk1:setVisible(false)
						icon_cargoOk:setVisible(true)
						tn:setVisible(shipBubble ~= "null")
					elseif NewNavigationCtl:getIsViewDubble() then 
                        shipBubble = "new_navigation"
						for _, data in ipairs(bubbleData) do
							data.icon:setVisible(false)
						end
						icon_cargoOk:setVisible(false)
						icon_cargoOk1:setVisible(true)
						tn:setVisible(shipBubble ~= "null")

					else 
						local curTime = getTimeStamp()
						if intervalTime > 0 then
							local mod = math.mod(curTime - startTime, intervalTime)
							for _, data in ipairs(bubbleData) do
								if shipBubble == "null" and mod < atoi(data.duration_time) then
									shipBubble = data.function_name
									data.icon:setVisible(true)

									if  data.function_name == "maple_story" then 

										local mainCityLevel = FunBuildController:call("getMainCityLv")
										local cfgOpenLv = require("game.activity.MapleStory.ActivityMapleStoryCtl"):getInstance():getOpenLevel()
										local isVisible = false 
										if cfgOpenLv > mainCityLevel then 
											isVisible = false  
										else 
											local items = {36013514,36013515}
											for k,v in pairs(items) do
												local id = v
												local toolInfo = ToolController:call("getToolInfoForLua",tonumber(id))
												local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
												if cnt >= 10 then
													isVisible = true
													break
												end
											end 
										end 
										if isVisible == false then
											shipBubble = "null"
										end 
										data.icon:setVisible(isVisible)
									end 
								else
									data.icon:setVisible(false)
								end
							end
						end
						tn:setVisible(shipBubble ~= "null")
					end
					
					
					
				end),cc.DelayTime:create(1)))
				tact2:setTag(act_tag + 1)
				self:runAction(tact2)

			end))
			tact:setTag(act_tag)
			self:runAction(tact)
		end
	end
end

-- 雕像：排行榜
onEnterLuaHandler["9990017"] = function ( self )
	local open = CCCommonUtilsForLua:getPropByIdGroup("special_building","9990017","open")
	local default = FunBuildController:call("getMainCityLv") >= atoi(open)
	if isFunOpenByKey("TopRanking_GJ_paopao2020") and FunOpenController:isShowAndDef("ui_toprank", default) then
		local race = CCCommonUtilsForLua:call("RACETYPE")
		if race ~= RACE_TYPE_WEI_JING and race ~= RACE_TYPE_DA_HE then
			local build_id = 9990017
			local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("CavalryStatue1"))
			local tn = cc.Node:create()
			self:tryAddNodeOnupBuildByPos(cc.p(ox,oy),tn,build_id)
			tn:setLocalZOrder(2110)
			local px,py = tn:getPosition()
			tn:runAction(utils.getUpDownAction(px,py + 25,py,1))

			-- btn 
			local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
			btn:setPreferredSize(cc.size(100, 100))
			btn:addHandleOfControlEvent(function ( pSender )
				if SceneController:call("isHFViewPortModel") then
					return
				end
				SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
				pSender:setTouchEnabled(false)
				pSender:runAction(utils.getDelayAction(0.5,function (  )
					pSender:setTouchEnabled(true)
				end))
				
				local titleXml = CCCommonUtilsForLua:call("getPropByIdGroup","extreme_leaderboard_info","20400028","title")
				local titleStr = ""
				for _, value in ipairs(string.split(titleXml ,"|") or {}) do
					if value == nil or (value ~= "114110" and getLang(value) == getLang("114110")) then
						titleStr = string.format("%s%s", titleStr, value)
					else
						titleStr = string.format("%s%s", titleStr, getLang(value))
					end
				end
				local location = CCCommonUtilsForLua:call("getPropByIdGroup","extreme_leaderboard_info","20400028","location")
				local typeXml = location == "1" and "group" or "local"
				local param = {type = typeXml, title = titleStr}
				local view = Drequire("game.rank.DominationRankView"):create(param)
				PopupViewController:addPopupInView(view)

			end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
			tn:addChild(btn)
			btn:setSwallowsTouches(false)
			-- bg
			local bg = CCLoadSprite:createSprite("but_03.png")
			tn:addChild(bg)
			-- icon
			local icon = CCLoadSprite:createSprite("ICON_ranking_jgsl.png")
			tn:addChild(icon)
		end
	end
end

--校场上方骑士系统icon
onEnterLuaHandler["427000"] = function ( self )
	if isCrossServerNow() then
		return
	end
	if FunOpenController:isShow("fun_knightHall") == false then
		return
	end
	local mainController = require("game.knightActivity.KnightActivityController"):getInstance()
	local levelController = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
	if not mainController:checkIsOpen() then
		return 
	end
	local newTag = 4270001
	-- 先创建node信息，用于挂载判断函数
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	local knightActIconNode = touchLayer:getChildByTag(newTag)
	if knightActIconNode == nil then
		knightActIconNode = cc.Node:create()
		self:tryAddNodeOnupBuild(427000,knightActIconNode,newTag)
	else
		knightActIconNode:stopAllActions()
	end
	knightActIconNode:setLocalZOrder(2200)

	local function deleyRunAction()			
		local tn = knightActIconNode:getChildByTag(100)
		local rpCnt = mainController:getRedDotNum() + levelController:getRedDotNum()
		if rpCnt > 0 then
			if tn == nil then
				tn = cc.Node:create()
				local posX = -10
				local _raceType = CCCommonUtilsForLua:call("RACETYPE")
				if _raceType == RACE_TYPE_ARAB then
					posX = -34
				end
				tn:setPosition(posX, 40)
				local px,py = tn:getPosition()
				tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
				-- btn 
				local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
				btn:setPreferredSize(cc.size(100, 100))
				btn:addHandleOfControlEvent( 
					function ( pSender )
						if SceneController:call("isHFViewPortModel") then
							return
						end
						pSender:setTouchEnabled(false)
						pSender:runAction(utils.getDelayAction(0.5,
						function (  )
							pSender:setTouchEnabled(true)
						end))
						tn:setVisible(false)
						mainController:openMainView()
					end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
				tn:addChild(btn)
				btn:setSwallowsTouches(false)
				-- bg
				local bg = CCLoadSprite:createSprite("bnt_02.png")
				tn:addChild(bg)
				-- icon
				CCLoadSprite:call("loadDynamicResourceByName", "KnightActivity")
				local icon = CCLoadSprite:createSprite("knightActivity_icon.png")
				icon:setScale(0.8)
				tn:addChild(icon)

				knightActIconNode:addChild(tn)
				tn:setTag(100)
			end
			tn:setVisible(true)
		else
			if tn then
				tn:setVisible(false)
			end
		end
	end
	knightActIconNode:runAction(utils.getDelayAction(300, deleyRunAction))
	deleyRunAction()
end

--市场汽包  添加藏宝图汽包
onEnterLuaHandler["401000"] = function ( self )
	if isCrossServerNow() then
		return
	end
	local ctl = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr"):getInstance()

	if not CCCommonUtilsForLua:isFunOpenByKey("night_market") then
		return 
	end

	if isCrossServerNow() then
	--	CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
		return nil
   end
	
	local newTag = 401001
	-- 先创建node信息，用于挂载判断函数
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	local marketActIconNode = touchLayer:getChildByTag(newTag)
	if marketActIconNode == nil then
		marketActIconNode = cc.Node:create()
		self:tryAddNodeOnupBuild(401000,marketActIconNode,newTag)
	else
		marketActIconNode:stopAllActions()
	end

	local function deleyRunAction()			
		local tn = marketActIconNode:getChildByTag(100)
		local rpCnt = ctl.leftUseTimes
		if rpCnt > 0 then
			if tn == nil then
				tn = cc.Node:create()
				local posX = -10
				local _raceType = CCCommonUtilsForLua:call("RACETYPE")
				if _raceType == RACE_TYPE_ARAB then
					posX = -34
				end
				tn:setPosition(posX, 40)
				local px,py = tn:getPosition()
				tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
				-- btn 
				local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
				btn:setPreferredSize(cc.size(100, 100))
				btn:addHandleOfControlEvent( 
					function ( pSender )
						if SceneController:call("isHFViewPortModel") then
							return
						end
						SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
						pSender:setTouchEnabled(false)
						pSender:runAction(utils.getDelayAction(0.5,
						function (  )
							pSender:setTouchEnabled(true)
						end))
						tn:setVisible(false)
						ctl:openUI()
						LogController:sendUserBehaviorEvent("building", 3, "401000", "bubble", "nightMarket")
					end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
				tn:addChild(btn)
				btn:setSwallowsTouches(false)
				-- bg
				local bg = CCLoadSprite:createSprite("bnt_02.png")
				tn:addChild(bg)
				-- icon
				CCLoadSprite:call("loadDynamicResourceByName", "TreasureMap_face")
				local icon = CCLoadSprite:createSprite("treasureMap.png")
				icon:setScale(0.8)
				tn:addChild(icon)

				marketActIconNode:addChild(tn)
				tn:setTag(100)
			end
			tn:setVisible(true)
		else
			if tn then
				tn:setVisible(false)
			end
		end
	end
	marketActIconNode:runAction(utils.getDelayAction(300, deleyRunAction))
	deleyRunAction()
end

--旗帜抽卡Icon
onEnterLuaHandler["9990001"] = function ( self, dict )
	if true then return false end -- 屏蔽旗帜气泡
	if(not isFunOpenByKey("formation_train_period")) then
		return
    end
	local build_id = 9990001
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	touchLayer:removeChildByTag(build_id)

	dict = tolua.cast(dict, 'CCDictionary')
    if(not dict) then
        dict = CCDictionary:create()
        dict:setObject(CCString:create("get_drawState"),"action");
        local ctrl = require('game.formationTrain.FormationTrainCtr'):getInstance()
        ctrl:todoFormationTrain(dict)
    end
    local show = dict:valueForKey("show"):intValue()
    if(show == 0)then
        return
    end
    local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("BuildFlagIcon"))
	local root = cc.Node:create()
	self:tryAddNodeOnupBuildByPos(cc.p(ox,oy),root,build_id)
	root:setLocalZOrder(2110)
	local px,py = root:getPosition()

    CCLoadSprite:call('loadDynamicResourceByName', "FormationTrain_face");
    local fSprBg = CCLoadSprite:call('createScale9Sprite', "bnt_02.png"); --替换背景
    fSprBg:setPreferredSize(CCSizeMake(100, 100))
    root:addChild(fSprBg)
    local iconName =  dict:valueForKey("pic"):getCString()
    local fSpr =CCLoadSprite:call('createSprite', iconName)
    CCCommonUtilsForLua:setSpriteMaxSize(fSpr, 80, true)
    root:addChild(fSpr)

    local mb1 = cc.MoveBy:create(0.8, CCPointMake(0, 30))
    local seq = cc.Sequence:create(mb1, mb1:reverse())
    root:runAction(cc.RepeatForever:create(seq));
    
    local  btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
    btn:setPreferredSize(CCSize(100, 100))
    btn:setAnchorPoint(ccp(0.5, 0.5))
    btn:setTouchPriority(4)
    root:addChild(btn)
    btn:setSwallowsTouches(false)
    btn:addHandleOfControlEvent(function(...) 
		if SceneController:call("isHFViewPortModel") then
			return
		end
		FormationTrainCtr:getInstance():jumpView('luck')
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
end

local hideOtherIcon = function (self, buildNode)
	-- 隐藏c中建筑气泡
	--隐藏其它的
    local signLayer = self:getSignLayer()
	if signLayer then
		local find_func = function (  )
			local all_txt_node = {}
			for _,v in ipairs(signLayer:getChildren(  )) do
				if v.getLocalZOrder and v:getLocalZOrder() == 100000000 then
					table.insert(all_txt_node,v)
				end
			end

			local bx,by = buildNode:getPosition(  )
			local find_txt
			for _,v in ipairs(all_txt_node) do
				local tx,ty = v:getPosition(  )
				local dx,dy = tx - bx,ty - by
				if (dx > 0 and dx <= 150) and (dy > 0 and dy <= 120) then
					find_txt = v
					break
				end
			end
			return find_txt
		end

		local find_txt = find_func()
		local tact = cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(function (  )
			if find_txt then
				find_txt:setVisible(false)
			end
		end),cc.DelayTime:create(0.1)))
		self:runAction(tact)
	end
end

--酒馆
onEnterLuaHandler["99900051"] = function ( self )

	--CCCommonUtilsForLua:isFunOpenByKey("desco_activity") == false

	local build_id = 9990005
	local build_tag = 99900051
	local build_id_str = tostring(build_tag)
	if isFunOpenByKey("special_building_unlock") then
		local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","special_building",tostring(build_id),"open"))
		if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
			return
		end
	end

	local check_key = string.format("m_%d_cnt",build_tag)
	self[check_key] = self[check_key] or 30
	local buildNode = self:call("getNodeById",build_id)
	if (not buildNode ) and self[check_key] > 0  then
		self[check_key] = self[check_key] - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler[build_id_str](self)
		end))
		return
	end
	local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("GoldBoxBubble"))
	local root = cc.Node:create()
	local buildNode = self:tryAddNodeOnupBuild(build_id,root,build_tag,ox,oy,5)
	if not buildNode then
		return
	end

    local pageData = ActivityController.getInstance():getBPPageData(true) 
	local pageCnt = #pageData

	local bOpen = true
	if GlobalDataCtr.checkIsGreenServer() then
		bOpen = CCCommonUtilsForLua:isFunOpenByKey("desco_activity")
	else
		bOpen = isFunOpenByKey('activity_bp_page')
	end

	if DynamicResourceController2:call("checkDynamicResource", "BPList_face") == false then
		return
	end

	if pageCnt > 0 and bOpen and DynamicResourceController2:call("checkDynamicResource", "BPList_face") then
		
		local activityId = pageData[1].pageConfig.call_activity
		local bubbleIcon = pageData[1].pageConfig.bubble or "bpEquiment_icon"
		local index = 1

		local function onClick()
			if SceneController:call("isHFViewPortModel") then
				return
			end
			SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
			-- BPActivityController:getInstance():openBPView(nil, activityId)
			ActivityController.getInstance():shouActUIById(activityId)
		end

		local fSprBg = CCLoadSprite:call('createScale9Sprite', "bnt_02.png"); --替换背景
		fSprBg:setPreferredSize(CCSizeMake(100, 100))
		root:addChild(fSprBg)
		CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")

		local bubble = CCLoadSprite:call('createSprite', bubbleIcon .. ".png")
		root:addChild(bubble)
		
		local changeCountMax = 1 --默认要进入
		local changeCount = 0
		--轮换气泡
		if pageCnt > 1 then
			local delayTime = 0.15
			local function changeIcon()

				if changeCountMax ~= 0 and  changeCount >  changeCountMax then 
					index = index + 1
					if index > pageCnt then index = 1 end

					activityId = pageData[index].pageConfig.call_activity
					bubbleIcon = pageData[index].pageConfig.bubble or "bpEquiment_icon"
					changeCountMax =  tonumber(pageData[index].pageConfig.weight)
					changeCount = 0
					local sf = CCLoadSprite:call("loadResource", bubbleIcon .. ".png")
					bubble:setSpriteFrame(sf)
				else 
					changeCount  = changeCount +1 
				end 
			end

			local delay = cc.DelayTime:create(delayTime)
			local func = cc.CallFunc:create(changeIcon)
			local seq = cc.Sequence:create(delay, func)
			local forever = cc.RepeatForever:create(seq)
			bubble:stopAllActions()
			bubble:runAction(forever)
		end
		
		local px,py = root:getPosition()
		root:runAction(utils.getUpDownAction(px, py + 25, py, 1))
		local  btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
		btn:setPreferredSize(CCSize(100, 100))
		btn:setAnchorPoint(ccp(0.5, 0.5))
		btn:setTouchPriority(4)
		root:addChild(btn)
		btn:setSwallowsTouches(false)
		btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

		hideOtherIcon(self, buildNode)
	end

	local mainCityLv = FunBuildController:call("getMainCityLv")
	if isFunOpenByKey("parkour_game_main") and mainCityLv >= 3 then
		local PaoKuController = require("game.paoku.PaoKuController").getInstance()
		local mainData = PaoKuController:getMainData()
		if not mainData or not mainData.curId then
			local function cb()
				CCSafeNotificationCenter:postNotification("msg.activity.init")
			end
			PaoKuController:reqData("ParkourGame_3", cb)
			print("sgsjhdgflsd")
		else 
			if PaoKuController:checkMainCurLevelCanAttack() then
				print("sgsjhdgflsd1111")
				local function onClick()
					SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
					local ctrl = require("game.paoku.PaoKuController").getInstance()
					ctrl:playGame("ParkourGame_3")
				end
				PaoKuController:loadPaoKuResByName("PaoKuGame_face")
				local bg = CCLoadSprite:call("createSprite", "but_03.png")
				root:addChild(bg)

				local bubble = CCLoadSprite:call('createSprite', "limingjiuguan_icon_xiaoyouxi.png")
				root:addChild(bubble)

				local px,py = root:getPosition()
				root:runAction(utils.getUpDownAction(px, py + 25, py, 1))
				local  btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
				btn:setPreferredSize(CCSize(100, 100))
				btn:setAnchorPoint(ccp(0.5, 0.5))
				btn:setTouchPriority(4)
				root:addChild(btn)
				btn:setSwallowsTouches(true)
				btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

				hideOtherIcon(self, buildNode)
			end
		end
	end
end

-- 天空之境
onEnterLuaHandler["4450001"] = function ( self )
	-- 装备bp
	local activityId = '57653'

	local build_id = 445000
	local build_tag = 4450001
	local build_id_str = tostring(build_tag)

	local check_key = string.format("m_%d_cnt",build_tag)
	self[check_key] = self[check_key] or 30
	local buildNode = self:call("getNodeById",build_id)
	if ((not buildNode ) and self[check_key] > 0 or self[check_key] == 30) then
		self[check_key] = self[check_key] - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler[build_id_str](self)
		end))
		return
	end

	local mgrIns = require("game.TheHeavens.TheHeavensController").getInstance()
	if isCrossServerNow() or not (CCCommonUtilsForLua:isFunOpenByKey("sky_on") and (mgrIns:isUIV2Open() or mgrIns:isUIV2NewOpen())) then
		return
	end
	local levelLimit = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","building",tostring(build_id),"open"))
	if levelLimit > 0 and FunBuildController:call("getMainCityLv") < levelLimit then
		return
	end

	local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("TheHeavenBubble"))
	local root = Drequire("game.TheHeavens.TheHeavensBubble"):create()
	local buildNode = self:tryAddNodeOnupBuild(build_id,root,build_tag,ox,oy,5)
	if not buildNode then
		return
	end

	root:init()

	local thRedMgrIns = require('game.TheHeavens.TheHeavensRedDotMgr').getInstance()
	thRedMgrIns:cleanRedDotArr()
	thRedMgrIns:checkActHasRedDots()
end

-- 作坊
onEnterLuaHandler["4300001"] = function ( self )
	local build_id = 430000
	local build_tag = 4300001
	local build_id_str = tostring(build_tag)

	local check_key = string.format("m_%d_cnt",build_tag)
	self[check_key] = self[check_key] or 30
	local buildNode = self:call("getNodeById",build_id)
	if ((not buildNode ) and self[check_key] > 0 or self[check_key] == 30) then
		self[check_key] = self[check_key] - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler[build_id_str](self)
		end))
		return
	end

	if not CCCommonUtilsForLua:isFunOpenByKey("alchemy_workshop_bubble") then
		return
	end
	local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("AlchemyWorkShopBubble"))
	local root = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopBubble"):create()
	local buildNode = self:tryAddNodeOnupBuild(build_id,root,build_tag,ox,oy,5)
	if not buildNode then
		return
	end
	root:setLocalZOrder(2100000)
	root:init()

	local awsRedMgrIns = require('game.workShop.Alchemy2024.AlchemyWorkShopRedDotMgr').getInstance()
	awsRedMgrIns:cleanRedDotArr()
	awsRedMgrIns:checkActHasRedDots()
end


--客服中心气泡
onEnterLuaHandler["9990004"] = function ( self )
	

	if not CCCommonUtilsForLua:isFunOpenByKey("new_customer_server_rp") then
		return nil
	end
   
	

	if isCrossServerNow() then
	--	CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
		return nil
   end
	
	local newTag = 9990004
	-- 先创建node信息，用于挂载判断函数
	local touchLayer = self:call("getTouchLayer")
	if nil == touchLayer then
		return
	end
	local marketActIconNode = touchLayer:getChildByTag(newTag)
	if marketActIconNode == nil then
		marketActIconNode = cc.Node:create()
		local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("CustomerServiceCenter"))
		self:tryAddNodeOnupBuildByPos({x= ox,y= oy},marketActIconNode,newTag)
		marketActIconNode:setLocalZOrder(2111)
	else
		marketActIconNode:stopAllActions()
	end

	local function deleyRunAction()			
		local tn = marketActIconNode:getChildByTag(100)
		local rpCnt = GlobalData:call("getAFCustmerCount")
		if rpCnt > 0 then
			if tn == nil then
				tn = cc.Node:create()
				local px,py = tn:getPosition()
				tn:runAction(utils.getUpDownAction(px,py + 25,py,1))
				-- btn 
				local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
				btn:setPreferredSize(cc.size(100, 100))
				btn:addHandleOfControlEvent( 
					function ( pSender )
						if SceneController:call("isHFViewPortModel") then
							return
						end
						pSender:setTouchEnabled(false)
						pSender:runAction(utils.getDelayAction(0.5,
						function (  )
							pSender:setTouchEnabled(true)
						end))
						tn:setVisible(false)
						FaqHelper:call("getInstance"):call("showFaqHome")
						rpCnt = 0
						--LogController:sendUserBehaviorEvent("building", 3, "9990004", "bubble", "nightMarket")
					end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
				tn:addChild(btn)
				btn:setSwallowsTouches(false)
				-- bg
				local bg = CCLoadSprite:createSprite("bnt_02.png")
				tn:addChild(bg)
				-- ico
				local icon = CCLoadSprite:createSprite("icon_contactCenter.png")
				icon:setScale(0.8)
				tn:addChild(icon)

				marketActIconNode:addChild(tn)
				tn:setTag(100)
			end
			tn:setVisible(true)
		else
			if tn then
				tn:setVisible(false)
			end
		end
		marketActIconNode:runAction(utils.getDelayAction(5, deleyRunAction))
	end
	marketActIconNode:runAction(utils.getDelayAction(5, deleyRunAction))
	-- deleyRunAction()
end


-- 奇迹建筑气泡
onEnterLuaHandler["4220001"] = function(self)
	local build_id = 422000
	local build_tag = 4220001
	local build_id_str = tostring(build_tag)

	local check_key = string.format("m_%d_cnt",build_tag)
	self[check_key] = self[check_key] or 30
	local buildNode = self:call("getNodeById",build_id)
	if ((not buildNode ) and self[check_key] > 0 or self[check_key] == 30) then
		self[check_key] = self[check_key] - 1
		self:runAction(utils.getDelayAction(5,function (  )
			onEnterLuaHandler[build_id_str](self)
		end))
		return
	end

	--local ox,oy = unpack(ImperialScenePosManager.getInstance():getPosition("GoldBoxBubble"))
	local root = cc.Node:create()
	local buildNode = self:tryAddNodeOnupBuild(build_id,root,build_tag, 80, 220)
	if not buildNode then
		return
	end

	if CCCommonUtilsForLua:isFunOpenByKey("magic_weapon") then
		CCLoadSprite:call("loadDynamicResourceByName", "MagicWeapon_face")
		local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()
		if MagicWeaponController:checkHasCanUpgrade() then
			local function onClick()
				SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
				if DynamicResourceController2:call("checkDynamicResource", "MagicWeapon_face") then    
                   	MagicWeaponController:openMagicWeaponView()
                else
                    DynamicResourceController2:call("bringFront", "MagicWeapon_face")
		            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
                end
			end
			local bg = CCLoadSprite:call("createSprite", "but_03.png")
			root:addChild(bg)

			local bubble = CCLoadSprite:call('createSprite', "rukou_icon_shenqi.png")
			root:addChild(bubble)

			local px,py = root:getPosition()
			root:runAction(utils.getUpDownAction(px, py + 25, py, 1))
			local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
			btn:setPreferredSize(CCSize(100, 100))
			btn:setAnchorPoint(ccp(0.5, 0.5))
			btn:setTouchPriority(4)
			root:addChild(btn)
			btn:setSwallowsTouches(true)
			btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

			hideOtherIcon(self, buildNode)
		end
	end
end


return ImperialSceneEnterHandler
