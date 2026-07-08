local LibaoCommonFunc = {}

local saveGroupIndexKey = "key.libao.group.index"
function LibaoCommonFunc.parseFunction(itemList, str, mtype)
	if not str or str == "" then
		return
	end
	local list = string.split(str, "|")
	for key, tmp in pairs(list) do
		if tmp ~= "" then
			local tbl = string.split(tmp, ";")
			local newTbl = {}
			newTbl.type = tonumber(tbl[3]) or mtype
			newTbl.itemId = tbl[1]
			newTbl.num = tonumber(tbl[2]) or 1
			table.insert(itemList, 1, newTbl)
		end
	end
end

--处理优惠券信息(使用优惠券可以获取更多物品)
function LibaoCommonFunc.parseCouponInfo( itemList,  couponItem)
	-- dump(itemList,"parseCouponInfo+++")
	if not couponItem or not itemList or couponItem=="" then 
		return 
	end
	local list = string.split(couponItem, "|")
	for kc, vc in pairs(list) do
		if vc and vc ~= "" then
			local tbl = string.split(vc, ";")
			if tbl and #(tbl)==2 then
				for ki, vi in pairs(itemList) do
					if vi and (vi.itemId == tbl[1]) then 
						vi.couItemCount = tbl[2] --使用优惠券后可获得物品的数量
					end
				end
			end 
		end
	end
	-- dump(itemList,"parseCouponInfo2+++")
end

local FestivalStoreController = require("game.activity.FestivalStore.FestivalStoreController").new()
local FestivalFlopCardController = require("game.activity.festivalFlopCard.FestivalFlopCardController").new()

function LibaoCommonFunc.getGoldItemList_modifyLibaoV1(itemData, beShowShine)
	local itemTmpList = {}
	LibaoCommonFunc.parseFunction(itemTmpList, itemData.item, 0)
	LibaoCommonFunc.parseFunction(itemTmpList, itemData.equipment, 1)
	LibaoCommonFunc.parseCouponInfo(itemTmpList, itemData.couponItem)

	if beShowShine and itemData.para3 ~= "" then
		local curColorType = 5
		local index = 1
		local endIndex = 0
		local tbl = string.split(itemData.para3, "|")
		for key, data in pairs(tbl) do
			endIndex = endIndex + tonumber(data)
			for i = index, endIndex do
				if itemTmpList[i] then
					itemTmpList[i].shine = curColorType
				end
			end
			index = endIndex + 1
			-- endIndex
			curColorType = curColorType - 1
			if curColorType < 0 then
				break
			end
		end
	end

	local ex_itemTmpList = {}
	local extraData = ActivityController.getInstance():getActExtraItemData(itemData.product_id, itemData.type)
	for i, item in pairs(extraData or {}) do
		item.shine = 5
		table.insert(ex_itemTmpList, i, item)
	end

	-- 此处增加联盟团购数据，type设为10
	if itemData.options and #itemData.options > 0 then
		local groupIndex = tonumber(cc.UserDefault:getInstance():getStringForKey(itemData.id..saveGroupIndexKey, "1")) or 1
		-- dump("  getGoldItemList groupIndex is: "..groupIndex)
		local newTbl = {}
		newTbl.type = 10
		newTbl.groupItemList = {}
		LibaoCommonFunc.parseFunction(newTbl.groupItemList, itemData.options[groupIndex], 0)
		LibaoCommonFunc.parseCouponInfo(newTbl.groupItemList, itemData.couponItem)
		table.insert(itemTmpList, 1, newTbl)
	end
	return itemTmpList,ex_itemTmpList
end

function LibaoCommonFunc.getGoldItemList(itemData, beShowShine)
	local itemTmpList = {}
	LibaoCommonFunc.parseFunction(itemTmpList, itemData.item, 0)
	LibaoCommonFunc.parseFunction(itemTmpList, itemData.equipment, 1)
	LibaoCommonFunc.parseCouponInfo(itemTmpList, itemData.couponItem)

	if beShowShine and itemData.para3 ~= "" then
		local curColorType = 5
		local index = 1
		local endIndex = 0
		local tbl = string.split(itemData.para3, "|")
		for key, data in pairs(tbl) do
			endIndex = endIndex + tonumber(data)
			for i = index, endIndex do
				if itemTmpList[i] then
					itemTmpList[i].shine = curColorType
				end
			end
			index = endIndex + 1
			-- endIndex
			curColorType = curColorType - 1
			if curColorType < 0 then
				break
			end
		end
	end

	local extraData = ActivityController.getInstance():getActExtraItemData(itemData.product_id, itemData.type)
	for i, item in pairs(extraData or {}) do
		item.shine = 5
		table.insert(itemTmpList, i, item)
	end

	-- 此处增加联盟团购数据，type设为10
	if itemData.options and #itemData.options > 0 then
		local groupIndex = tonumber(cc.UserDefault:getInstance():getStringForKey(itemData.id..saveGroupIndexKey, "1")) or 1
		-- dump("  getGoldItemList groupIndex is: "..groupIndex)
		local newTbl = {}
		newTbl.type = 10
		newTbl.groupItemList = {}
		LibaoCommonFunc.parseFunction(newTbl.groupItemList, itemData.options[groupIndex], 0)
		LibaoCommonFunc.parseCouponInfo(newTbl.groupItemList, itemData.couponItem)
		table.insert(itemTmpList, 1, newTbl)
	end
	return itemTmpList
end

function LibaoCommonFunc.getGroupItemList(itemData)
	-- 此处增加联盟团购数据，type设为10
	local itemTmpList = {}
	if itemData.options then
		for key, groupItemList in pairs(itemData.options) do
			local newTbl = {}
			LibaoCommonFunc.parseFunction(newTbl, groupItemList, 0)
			itemTmpList[#itemTmpList + 1] = newTbl
		end
	end
	return itemTmpList
end

function addBlingParticle(parentNode, blingScale)
    for j=0,2 do
        local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
        particle:setScale(blingScale or 1)
        particle:setContentSize(cc.size(99999,99999))
        parentNode:addChild(particle, -1)
    end
end

-- itemData{
	-- type 0道具,1装备	，-1特殊类型，需要在realType传入真实类型
	-- itemId 
	-- num
	-- desScale, 描述信息节点的缩放倍数
	--isBling,是否有发光特效
	--blingScale,发光特效缩放比
	-- txtBg 道具文本背景
-- } 
-- iconNode 展示icon，iconSize icon大小,直接填值，而非cc.size
-- nameLabel 及 numLabel  物品名和数量的label
-- nameWithNum 是否名称里面带数量
-- beTouch 是否支持触摸函数
-- touchParentNode 触摸范围
-- otherParams 其它参数
-- otherParams.touchShowTime 点击后过多少时间才弹详细框
-- otherParams.notShowBoxDetail 是否屏蔽点击宝箱显示详细内容
function LibaoCommonFunc.createItemInfoShow(itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode, touchIcon, otherParams)
	local nameStr
    iconNode:removeAllChildren()
    if itemData.isBling then 
    	addBlingParticle(iconNode, itemData.blingScale)
    end
    local thisColor = nil
	if itemData.type == 0 then
		local itemId_Int = atoi(itemData.itemId)
    	if itemId_Int < 10 then    -- 资源
			local pic = RewardController:call("getPicByType", itemId_Int)
    		nameStr = CCCommonUtilsForLua:call("getResourceNameByType", itemId_Int)
    		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
			CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
			iconBg:setTag(GOODS_BG_TAG)
    		iconNode:addChild(iconBg)
    		local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize-4, true)
			iconNode:addChild(icon)
		elseif itemId_Int == 12 then
			nameStr = getLang("111101")	--111101=铜币
    		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
			CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
			iconBg:setTag(GOODS_BG_TAG)
    		iconNode:addChild(iconBg)
			local icon = CCLoadSprite:call("createSprite", "Lottery_bargaining-chip1.png")
    		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize - 4, true)
			iconNode:addChild(icon)
		elseif itemId_Int == 13 then
			nameStr = getLang("111102")	--111102=龙币
    		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
			CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
			iconBg:setTag(GOODS_BG_TAG)
    		iconNode:addChild(iconBg)
			local icon = CCLoadSprite:call("createSprite", "Lottery_bargaining-chip2.png")
    		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize - 4, true)
			iconNode:addChild(icon)
		elseif itemId_Int == 100 then
			nameStr = getLang("111107")	--111107=幸运宝箱
    		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
			CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
			iconBg:setTag(GOODS_BG_TAG)
    		iconNode:addChild(iconBg)
			local icon = CCLoadSprite:call("createSprite", "Lottery_baoxiang.png")
    		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize - 4, true)
			iconNode:addChild(icon)
		else    -- 道具
			CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
			CCCommonUtilsForLua:call("createGoodsIcon", itemId_Int, iconNode, CCSizeMake(iconSize, iconSize))
			local vanishTime = tonumber(CCCommonUtilsForLua:call("getPropById", itemData.itemId, "vanishTime"))
			nameStr = getLang(CCCommonUtilsForLua:call("getPropById", itemData.itemId, "name"))
			-- vanishTime = 43200
			if vanishTime and vanishTime > 0 then
				local hour = math.floor(vanishTime / 60)
			    local day = 0
			    if hour > 24 then
			        day = math.floor(hour / 24)
			        hour = hour - day * 24
			    end
			    if day > 0 then
			    	if hour > 0 then
			    		nameStr = nameStr..getLang("101506", day, hour)
			    	else
			    		nameStr = nameStr..getLang("101504", day)
			    	end
			    else
		    		nameStr = nameStr..getLang("101505", hour)
			    end
			end
    	end

    	
    elseif itemData.type == 1 then
    	-- 装备
    	local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", tonumber(itemData.itemId)) --EquipmentInfo
        if not eInfo then
            return
        end

        local ei_name = eInfo:call("getName")
        local ei_color = eInfo:call("getColor")
        thisColor = tonumber(ei_color)

        nameStr = getLang(ei_name)
        local ebgPath = CCCommonUtilsForLua:call("getToolBgByColor", ei_color)

        local ebgIcon = CCLoadSprite:call("createSprite", ebgPath) -- Sprite
		CCCommonUtilsForLua:call("setSpriteMaxSize", ebgIcon, iconSize, true)
		ebgIcon:setTag(GOODS_BG_TAG)
        iconNode:addChild(ebgIcon)

        local epicStr = CCCommonUtilsForLua:call("getIcon", tostring(itemData.itemId))
        local eicon = CCLoadSprite:call("createSprite", epicStr, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        CCCommonUtilsForLua:call("setSpriteMaxSize", eicon, iconSize-4, true)
		iconNode:addChild(eicon)
	elseif itemData.type == 2 then
		--龙技能 itemData.itemId
		nameStr = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemData.itemId), "name"))
		local color = (tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemData.itemId), "quality")) or 0)
		local ebgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
        local ebgIcon = CCLoadSprite:call("createSprite", ebgPath)
		CCCommonUtilsForLua:call("setSpriteMaxSize", ebgIcon, iconSize, true)
		ebgIcon:setTag(GOODS_BG_TAG)
		iconNode:addChild(ebgIcon)
		
		local epicStr = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemData.itemId), "icon")..".png"
        local eicon = CCLoadSprite:call("createSprite", epicStr, CCLoadSpriteType.CCLoadSpriteType_DRAGON_SKILL)
        CCCommonUtilsForLua:call("setSpriteMaxSize", eicon, iconSize-4, true)
		iconNode:addChild(eicon)

	elseif itemData.type == 3 then	 --【Awen】装备宝石
		CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")

		nameStr = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(itemData.itemId), "name"))
		local color = (tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(itemData.itemId), "color")) or 0)
		local colorPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
        local colorSpr = CCLoadSprite:call("createSprite", colorPath)
		CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, iconSize, true)
		colorSpr:setTag(GOODS_BG_TAG)
		iconNode:addChild(colorSpr)
		
		local iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(itemData.itemId), "icon")..".png"
        local iconSpr = CCLoadSprite:call("createSprite", iconPath)
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, iconSize-4, true)
		iconNode:addChild(iconSpr)
	elseif itemData.type == 4 then -- R英雄信物
		HeroBadgeController:getInstance():loadBadgeRes()
		local control = HeroBadgeController:getInstance()
		local configModel = control:getConfigModel()
		local config = configModel:getBadgeBaseByHeroBadgeGoodsId(itemData.itemId)
		nameStr = getLang(config.name)
		local HeroBadgeRewardItem = Drequire('game.hero.badge.HeroBadgeRewardItem')
		local item = HeroBadgeRewardItem:create()
		item:refreshCellById(itemData.itemId, 1)
		item:setItemSize(iconSize)
		iconNode:addChild(item)
	elseif itemData.type == 5 then -- pve装备
		local equipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
		local equipUitls = PveEquipmentMgr.getInstance():getEquipUtils()
		local equipData = equipQuery:getXmlEuipDataById(itemData.itemId)
		nameStr = getLang(equipData.name)
		local userTimes = otherParams and atoi(otherParams.useTimes) or 0
		local item = equipUitls.createPveEquipIcon( itemData.itemId, iconSize, userTimes)
		iconNode:addChild(item)
	elseif itemData.type == 6 then -- 阿卡姆炼金实验工厂 所需的4种资源
		local resName = CCCommonUtilsForLua:call("getParamByGroupAndKey", "arkham_res", "type", itemData.itemId, "name")
		nameStr = getLang(resName)
		local iconName = CCCommonUtilsForLua:call("getParamByGroupAndKey", "arkham_res", "type", itemData.itemId, "icon")
		dump(iconName)
		local icon = CCLoadSprite:call("createSprite",  iconName..".png")
		iconNode:addChild(icon)
	elseif itemData.type == 7 then -- 天空家园 装饰品
		local ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()

		local config = ctl:findConfigById(itemData.itemId)
    	local curQuality = config.quality
		local bgName = ctl:getOrnamentBgByQuality(curQuality)
		local bg = cc.Sprite:create()
		bg:setDisplayFrame(CCLoadSprite:call('loadResource', bgName ))
		iconNode:addChild(bg)
		CCCommonUtilsForLua:setSpriteMaxSize(bg, iconSize-4, true)
		nameStr = getLang(config.name)
		local icon = CCLoadSprite:call("createSprite",  config.icon..".png")
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize-4, true)
		iconNode:addChild(icon)
	elseif itemData.type == 9 or itemData.type == 47 then --老国王道具
		local model = OLegendItemController:getInstance():getItemModle()
		local config = model:getItemConfig(itemData.itemId)
		local colorPath = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(config.color))
        local ebgIcon = CCLoadSprite:call("createSprite", colorPath) -- Sprite
		CCCommonUtilsForLua:call("setSpriteMaxSize", ebgIcon, iconSize, true)
		ebgIcon:setTag(GOODS_BG_TAG)
        iconNode:addChild(ebgIcon)

		nameStr = getLang(config.name)
		local icon = CCLoadSprite:call("createSprite",  config.icon..".png")
		icon:setTag(GOODS_ICON_TAG)
		
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize-4, true)
		iconNode:addChild(icon)

	elseif itemData.type == -1 and itemData.realType then -- 其它类型
		local pic = RewardController:call("getPicByType", tonumber(itemData.realType), tonumber(itemData.itemId))
		nameStr = RewardController:call("getNameByType", tonumber(itemData.realType), tonumber(itemData.itemId))
		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
		iconBg:setTag(GOODS_BG_TAG)
		iconNode:addChild(iconBg)
		local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize-4, true)
		iconNode:addChild(icon)
	elseif itemData.type == 10 then --联盟荣誉
		nameStr = getLang("115810")
		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 0))
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
		iconBg:setTag(GOODS_BG_TAG)
		local icon = CCLoadSprite:call("createSprite", "Contribution_icon.png")
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize - 4, true)
		iconNode:addChild(icon)
	elseif itemData.type == 11 then --联盟积分
		nameStr = getLang("115815")
		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 0))
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
		iconBg:setTag(GOODS_BG_TAG)
		local icon = CCLoadSprite:call("createSprite", "Contribution_icon1.png")
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize - 4, true)
		iconNode:addChild(icon)
	else
		--不限制类型   就是简单地 根据图片名字展示信息
		--itemData = {picBG = "",pic ="",num = "",name = "",desc = ""}
        if itemData.picBG then
            local colorSpr = CCLoadSprite:call("createSprite",itemData.picBG or "")
            CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, iconSize, true)
            colorSpr:setTag(GOODS_BG_TAG)
            iconNode:addChild(colorSpr)
        end
        if itemData.name then
			nameStr = itemData.name
		end

		local icon = CCLoadSprite:call("createSprite", itemData.pic or "")
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize-4, true)
		iconNode:addChild(icon)
		

    end

    if beTouch then
		local touchLayer
		if otherParams and otherParams.touchLayer then
			touchLayer = otherParams.touchLayer
			touchIcon = touchLayer
		else
			touchLayer = cc.Layer:create()
			iconNode:addChild(touchLayer)
			touchLayer:setName('touchLayer')
			touchLayer:setContentSize(cc.size(iconSize, iconSize))
			touchLayer:setPosition(cc.p(0-iconSize*0.5, 0-iconSize*0.5))
			touchIcon = touchIcon or touchLayer
		end


		local descNode = nil
		-- iconNode:registerScriptHandler(function (event)
		-- 	if event == "cleanup" then
		-- 		if descNode then
		-- 			descNode:removeFromParent()
		-- 			descNode=nil 
		-- 		end
		-- 	end
		-- end)

		local touchBeginFlag = false
		local touchHandle = nil
		local touchPoint = nil

  		touchHandle = function( eventType, x, y, user_data, fromAction )
			if eventType == "began" then
				local hitOK = false
				if otherParams and otherParams.touchLayer then
					-- 外部 touchLayer: 用本地坐标判断，避免 ignoreAnchorPoint 导致 boundingBox 偏移
					local lp = touchIcon:convertToNodeSpace(cc.p(x, y))
					local sz = touchIcon:getContentSize()
					hitOK = iconNode:isVisible(true) and lp.x >= 0 and lp.x <= sz.width and lp.y >= 0 and lp.y <= sz.height
				else
					hitOK = iconNode:isVisible(true)
						and (not touchParentNode or touchInside(touchParentNode, x, y))
						and touchInside(touchIcon, x, y)
				end
				if hitOK then

					local touchTime = otherParams and otherParams.touchShowTime
					if touchTime and not fromAction then
						local actTag = 101
						if iconNode:getActionByTag(actTag) then
							iconNode:stopActionByTag(actTag)
						end

						local act = cc.Sequence:create(cc.DelayTime:create(touchTime),cc.CallFunc:create(function (  )
							touchHandle(eventType, x, y, nil, true)
						end))
						act:setTag(actTag)
						iconNode:runAction(act)
						return true
					end
					if iconNode.__touch_ev then
						touchPoint = ccp(x, y)
					end
					touchLayer.x = x
					touchLayer.y = y
					-- local pos = iconNode:convertToNodeSpace(cc.p(x, y))
					local curView = PopupViewController:call("getCurrentPopupView")
					if curView then
						local newPos = curView:convertToNodeSpace(cc.p(x, y))
						local tInfo = ToolController:call("getToolInfoForLua", atoi(itemData.itemId))
						if tInfo == nil and itemData.type == 0 then 
							if itemData.itemId ~= gtblGoodsId.fakePilaf then
								dump(itemData, "error,item info not found+++",10)
								return false
							end 
						end
						
						local name = ""
						if tInfo then
							name = tInfo:call("getName")
						end
						if itemData.itemId == gtblGoodsId.fakePilaf then 
							name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemData.itemId), "name"))
						end
						-- dump(name, " itemId["..itemData.itemId.."] name is:")
        				local content 
        				local setColor
        				if itemData.type == 0 or itemData.type == 8 then
        					content = getLang(CCCommonUtilsForLua:getPropById(tostring(itemData.itemId), "description"))
        					if itemData.newDesc then 
        						content = itemData.newDesc
        					end
        				elseif itemData.type == 1 then
        					--装备
   							local dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", itemData.itemId, "name")
   							name = getLang(dialog)
        					content = LibaoCommonFunc.getEquipDescById(itemData.itemId)
	        				if content == "" and thisColor then
	        					content = tostring(9440793 + thisColor)
	        				end
							setColor = EquipmentController:getEquipShowColor(tonumber(thisColor))
						elseif itemData.type == 2 then
							--龙技能
							local dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", itemData.itemId, "name")
							name = getLang(dialog)
							local descNumMax = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", itemData.itemId, "desc_num_max")) or 0
							local descPercent = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", itemData.itemId, "desc_num_percent")) or 0
							local percentStr = descPercent == 0 and "" or "%"
							local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemData.itemId), "desc_long")
							local descNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemData.itemId), "desc_num")) 
							local content1 = DragonController:getDragonSkillDesc(getLang(desc), string.format("%.2f", descNum)..percentStr, itemData.itemId)
                        	local content2 = descNumMax ~= 0 and "(max"..string.format("%.2f", descNumMax)..percentStr..")" or ""
        					content = content1..content2						
							
						elseif itemData.type == 3 then	 --【Awen】装备宝石
							local dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", itemData.itemId, "name")
							name = getLang(dialog)

							local effectDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", itemData.itemId, "effect_dialog")
							local _effectValue = CCCommonUtilsForLua:call("getPropByIdGroup","gem",itemData.itemId,"effect_value")
							local effectValue, effectMaxValue = require("game.equipment.gem.EquipmentGemController").getInstance():getGemEffectValue({id=itemData.itemId, level=itemData.level}, true)
							content = string.format("%s%s(max:%s)", getLang(effectDialog), effectValue, effectMaxValue)
						elseif itemData.type == 4 then -- R英雄信物
							local control = HeroBadgeController:getInstance()
							local configModel = control:getConfigModel()
							local config = configModel:getBadgeBaseByHeroBadgeGoodsId(itemData.itemId)
							name = getLang(config.name)
							content = getLang(config.desc)
						elseif itemData.type == 5 then -- pve装备
							local equipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
							local equipData = equipQuery:getXmlEuipDataById(itemData.itemId)
							name = getLang(equipData.name) .. 'Lv.' .. equipData.level_limit
							content = equipQuery:getBaseAttributeDes(itemData.itemId)
							if otherParams and otherParams.extraProperty then
								content = content .. equipQuery:getSpeAttributeDes(otherParams.extraProperty, otherParams.extraDialogId)
							end
						elseif itemData.type == 6 then --阿卡姆炼金实验工厂 所需的4种资源
							local resName = CCCommonUtilsForLua:call("getParamByGroupAndKey", "arkham_res", "type", itemData.itemId, "name")
							name = getLang(resName)
							content = getLang( CCCommonUtilsForLua:call("getParamByGroupAndKey", "arkham_res", "type", itemData.itemId, "desc"))
						elseif itemData.type == 7 then --家园装饰品
							local ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
							local config = ctl:findConfigById(itemData.itemId)
							name = getLang(config.name)
							content =  getLang(config.description)
						elseif itemData.type == 9 or itemData.type == 47 then --老国王道具
							local model = OLegendItemController:getInstance():getItemModle()
							local config = model:getItemConfig(itemData.itemId)
							name = getLang(config.name)
							content =  getLang(config.desc)
						elseif itemData.type == -1 and itemData.realType then -- 其它类型
        					content = getLang(CCCommonUtilsForLua:getPropById(tostring(itemData.itemId), "description"))
        					if itemData.newDesc then 
        						content = itemData.newDesc
        					end
						elseif itemData.type == 10 then
							name = getLang("115810")
        					content = getLang("53142826")
						elseif itemData.type == 11 then
							name = getLang("115815")
        					content = getLang("53142827")
        				else
        					if itemData.name and itemData.desc then 
        						name = itemData.name
        						content = itemData.desc
        					end
						end
						if descNode then
							descNode:removeFromParent()
		            		descNode=nil 
						end
					    descNode = CommonItemDescNode:call("create", name, content, false)
						curView:addChild(descNode)
						descNode:setName('pop_descNode')
					    local size = descNode:getContentSize()
					    local winSize = curView:getContentSize()
					    -- local x = newPos.x
					    -- local y = newPos.y
					    if newPos.x < size.width *0.5+10 then
					    	newPos.x = size.width *0.5+10
				    	elseif newPos.x > winSize.width - size.width *0.5-10 then
				    		newPos.x = winSize.width - size.width *0.5-10
					    end
					    if setColor then
					    	descNode:call("setContentColor", setColor)
					    end
					    newPos.y = newPos.y + size.height * 0.5
					    if newPos.y > winSize.height - size.height *0.5-90 then
					    	newPos.y = winSize.height - size.height *0.5-90
					    end
					    descNode:setPosition(newPos)
					    -- touchLayer.descNode = descNode
					    if touchLayer.extraTxt then
					    	descNode:call('setExtraText', touchLayer.extraTxt)
					    end
					    if itemData.desScale then 
					    	descNode:setScale(itemData.desScale)
					    end
						return true
					end
				end
			elseif eventType == "moved" then
				if descNode and cc.pGetDistance(cc.p(touchLayer.x, touchLayer.y), cc.p(x,y)) > 20 then
					descNode:removeFromParent()
		            descNode=nil 
		        end
			else
				if iconNode:getActionByTag(101) then
					iconNode:stopActionByTag(101)
				end
				if descNode then
					local notShowBoxDetail = otherParams and otherParams.notShowBoxDetail
					if not notShowBoxDetail then
						if LibaoCommonFunc.isBoxItem(itemData.type, itemData.itemId)
						and not itemData.hideBoxShow then
							local view = Drequire("game.CommonPopup.RewardBoxShowView"):create(tonumber(itemData.itemId))
							PopupViewController:addPopupView(view)
						elseif LibaoCommonFunc.isRandomBoxItem(itemData.type, itemData.itemId) then
							LibaoCommonFunc.showRewardsInfo( itemData.itemId )
						elseif LibaoCommonFunc.isMysteryBoxItem(itemData.type, itemData.itemId) then
							require("game.MysteryBox.MysteryBoxController"):getInstance():ShowDetailView(itemData.itemId)
						else
							-- dump("LibaoCommonFunc.isBoxItem:fubin === "..itemData.itemId)
						end
					end
					descNode:removeFromParent()
		            descNode=nil 
				end
				if iconNode.__touch_ev and touchPoint and ccpDistance(touchPoint, ccp(x, y)) < 10 then
					touchPoint = nil
					iconNode.__touch_ev:emit(iconNode, itemData)
				end
			end
		end
		touchLayer:unregisterScriptTouchHandler()
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)
	end

	if itemData.txtBg then
		local img = CCLoadSprite:call("createScale9Sprite", "Common666_frame_03.png")
		img:setContentSize(cc.size(iconSize, iconSize / 4))
		img:setPosition(cc.p(iconSize/2,-iconSize/2))
		img:setAnchorPoint(cc.p(1,0))
    	iconNode:addChild(img)
    end
	if nameLabel then
		if nameWithNum and itemData.num then
			nameStr = nameStr.." X"..CC_CMDITOA(itemData.num)
		end
		nameLabel:setString(nameStr)
	end
	if numLabel and itemData.num then
		if otherParams and otherParams.setKmg then
			numLabel:setString("X"..CC_ITOA_K(tonumber(itemData.num)))
		else
			numLabel:setString("X"..CC_CMDITOA(tonumber(itemData.num)))
		end
	end
end

function LibaoCommonFunc.showRewardsInfo( itemId )
	dump(itemId,"LibaoCommonFunc.showRewardsInfo+++")
	local rewardStr = CCCommonUtilsForLua:call("getPropById", itemId, "reward_info")
	dump(rewardStr,"rewardStr+++")
	if rewardStr ~= "" then 
	    local rewardVec = string.split(rewardStr, "|")
	    local rewardId = rewardVec[1]
	    local rwd = GlobalData:call("getCachedRewardData", rewardId)
	    local rwdData = arrayToLuaTable(rwd)

	    if #rwdData == 0 then
			dump("no rewards+++")
	        GlobalData:call("checkAndRequestRewardData", rewardId)
	    end
	    local titleName
	    if #rewardVec < 2 then  
	        titleName = getLang("9200246")
	    else
	        if rewardVec[2] == 0 then 
	            titleName = getLang("9200246")
	        else 
	            titleName = getLang("9200247")
	        end
	    end

	    dump("LibaoCommonFunc.showRewardsInfo ok+++")
	    local view = Drequire("commonView.RewardListShowView"):create({rewardId = rewardId, reward = rwdData, btnName = getLang("101274"), titleName = titleName, rewardInfo = rewardVec})
	    PopupViewController:addPopupView(view)
	end
end

--随机的箱子
function LibaoCommonFunc.isRandomBoxItem(toolType, toolId)
	if toolType == 0 then
		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(toolId))
		if toolInfo then
			local type1 = toolInfo:getProperty("type")
			local para1 = toolInfo:getProperty("para1")
			local rewardStr = CCCommonUtilsForLua:call("getPropById", toolId, "reward_info")
			local isBoxOK = (type1==5 and rewardStr~="")
			if isBoxOK then
				return true
			end
		end
	end
	return false
end

--可选的箱子
function LibaoCommonFunc.isBoxItem(toolType, toolId)
	if toolType == 0 and tonumber(toolId)>10 then
		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(toolId))
		if toolInfo then
			local type1 = toolInfo:getProperty("type")
			local para1 = toolInfo:getProperty("para1")
			if type1==46 and para1~="" then
				return true
			end
		end
	end
	return false
end

--神秘宝箱
function LibaoCommonFunc.isMysteryBoxItem(toolType, toolId)
	if toolType == 0 and tonumber(toolId)>10 then
		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(toolId))
		if toolInfo then
			local type1 = toolInfo:getProperty("type")
			local rewardStr = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", toolId, "reward_info")
			if type1==87 and rewardStr=="-1" then
				return true
			end
		end
	end
	return false
end

function LibaoCommonFunc.changeRewardToTbl(reward)
	local newTbl = {}
	newTbl.type = 0
    newTbl.isBling = reward.isBling
    newTbl.blingScale = reward.blingScale
	local rewardType = tonumber(reward.type)
	if rewardType == RewardTypeConfig.R_GOODS then
        newTbl.itemId = reward.value.id or reward.value.itemId
        newTbl.num = reward.value.num or reward.value.count
    elseif rewardType == RewardTypeConfig.R_EQUIP then
        newTbl.itemId = reward.value.id or reward.value.itemId
        newTbl.num = reward.value.num or reward.value.count
		newTbl.type = 1
	elseif rewardType == RewardTypeConfig.R_HONOR then
        newTbl = reward
		newTbl.num = reward.value or reward.count
		reward.type = 10
	elseif rewardType == RewardTypeConfig.R_ALLIANCE_POINT then
        newTbl = reward
		newTbl.num = reward.value or reward.count
		newTbl.type = 11
	elseif rewardType == RewardTypeConfig.R_DRAGON_SKILL_ID then
		newTbl.itemId = reward.value.id or reward.value.itemId
        newTbl.num = reward.value.num or reward.value.count
		newTbl.type = 2
	elseif rewardType == RewardTypeConfig.R_EQUIPMENT_GEM then	 --【Awen】装备宝石
		newTbl.itemId = reward.value.id or reward.value.itemId
		newTbl.num = reward.value.num or reward.value.count
		newTbl.level = reward.value.level or 1
		newTbl.type = 3
	elseif rewardType == RewardTypeConfig.R_HERO_BADGE then --R英雄信物
		newTbl.itemId = reward.value.id or reward.value.itemId
		newTbl.num = reward.value.num or reward.value.count
		newTbl.type = 4
	elseif rewardType == RewardTypeConfig.R_PVE_EQUIP then -- pve装备
		newTbl.itemId = reward.value.id or reward.value.configId
		if newTbl.itemId == nil then
			newTbl.itemId = reward.value.itemId
		end
		newTbl.num = reward.value.num or reward.value.count
		newTbl.type = 5
	elseif rewardType == RewardTypeConfig.R_ARKHAM_RESOURCE then -- 阿卡姆炼金实验工厂 所需的4种资源
		newTbl.itemId = reward.resourceType
		newTbl.num = reward.value
		newTbl.type = 6
	elseif rewardType == RewardTypeConfig.R_DECORATIONS then --天空家园 装饰品
		if reward.itemId then 
			newTbl.itemId = reward.itemId
			newTbl.num = reward.itemNum
		end
		if reward.value and reward.value.id then 
			newTbl.itemId = reward.value.id
			newTbl.num = reward.value.num
		end
		newTbl.type = 7
	elseif rewardType == RewardTypeConfig.R_DECORATIONS_SEASON then --天空家园 申购商店随机的赛季装饰品
		newTbl.itemId = reward.itemId
		newTbl.num = reward.itemNum
		newTbl.type = 7
	elseif rewardType == RewardTypeConfig.R_SKY_CAMP_GOLD then
		newTbl.itemId = reward.value.itemId
		newTbl.num = reward.value.num
		newTbl.pic = reward.value.pic
		newTbl.type = 8
	elseif rewardType == RewardTypeConfig.R_OUTLAND_ITEM then
		newTbl.itemId = reward.value.id or reward.value.itemId
		newTbl.num = reward.value.num
		newTbl.type = 47
    else
        newTbl.num = reward.value
        newTbl.itemId = reward.type
    end
	newTbl.txtBg = reward.txtBg
    newTbl.hideBoxShow = reward.hideBoxShow
    return newTbl
end
function LibaoCommonFunc.createRewardItemInfo(reward, iconNode, width, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode, otherParams)
	local newTbl = LibaoCommonFunc.changeRewardToTbl(reward)
    LibaoCommonFunc.createItemInfoShow(newTbl, iconNode, width, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode, nil, otherParams)
end


function LibaoCommonFunc.getItemLangDes(m_dataItem)
	local lbl = ""
	if m_dataItem.m_slogan ~= "" then
    	lbl = getLang(m_dataItem.m_slogan)
    elseif m_dataItem.item ~= "" then
    	local goldNum = tonumber(m_dataItem.gold_doller)
    	local itemTmpList = string.split(m_dataItem.item, "|")
    	local goodsPrice = 0
    	for key, str in pairs(itemTmpList) do
    		local tbl = string.split(str, ";")
    		-- dump(tbl, "tbl is: ")
    		local itemId = tbl[1]
    		local num = tonumber(tbl[2])
    		local price = tonumber(CCCommonUtilsForLua:getPropById(itemId, "price")) or 0
    		goodsPrice = goodsPrice + price*num
    	end

    	if goldNum > 0 or goodsPrice > 0 then
    		lbl = getLang("9000032", goldNum, goodsPrice)
    	end
    end

    return lbl
end

function LibaoCommonFunc.getGroupIndexById(id)
	local groupIndex = tonumber(cc.UserDefault:getInstance():getStringForKey(id..saveGroupIndexKey, "1")) or 1
	dump(" LibaoCommonFunc.getGroupIndexById is: "..groupIndex)
	return groupIndex
end

function LibaoCommonFunc.setGroupIndexById(id, index)
	cc.UserDefault:getInstance():setStringForKey(id..saveGroupIndexKey, tostring(index))
	dump(" LibaoCommonFunc.setGroupIndexById is: "..index)
	return index
end

function LibaoCommonFunc.setRewardToItemData(reward)
    local newTbl = {}
    newTbl.type = 0
    local rewardType = tonumber(reward.type)
    if rewardType == RewardTypeConfig.R_GOODS then
        newTbl.itemId = reward.value.id
        newTbl.num = reward.value.num
    elseif rewardType == RewardTypeConfig.R_EQUIP then
        newTbl.itemId = reward.value.id
        newTbl.num = reward.value.num
        newTbl.type = 1
    else
        newTbl.num = reward.value
        newTbl.itemId = reward.type
    end
    return newTbl
end
-- /itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum)
function LibaoCommonFunc.createItemInfoNode(baseNode, itemData, nodeWidth, iconSize, beNum)
	-- 物品框
	local startX = 10
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    itemkuang:setTag(1)
    local halfHeight = iconSize*0.5
    itemkuang:setPosition(cc.p(startX + halfHeight, halfHeight))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconSize, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setTag(2)
    iconNode:setPosition(cc.p(startX + halfHeight, halfHeight))

    -- 物品描述
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(255, 220, 160))
    nameLabel:setPosition(cc.p(startX + iconSize + 10, halfHeight))
    nameLabel:setAnchorPoint(cc.p(0, 0.5))
    baseNode:addChild(nameLabel)
    nameLabel:setTag(3)
    local nameWidth = nodeWidth - (iconSize + startX + 10)
    if beNum then
    	nameWidth = nameWidth - 50
    end
    nameLabel:setDimensions(250, 0)

    local numLabel = nil
    if beNum then
	    numLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
	    numLabel:setColor(cc.c3b(255, 220, 160))
	    numLabel:setPosition(cc.p(nodeWidth - 10, halfHeight))
	    baseNode:addChild(numLabel)
	    numLabel:setAnchorPoint(cc.p(1, 0.5))
	    numLabel:setTag(4)
    end

    nameWithNum = true
    if beNum then
    	nameWithNum = false
    end
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, iconSize-4, nameLabel, numLabel, nameWithNum)
end

function LibaoCommonFunc.createRewardItemNode(baseNode, reward, nodeWidth, iconSize, beNum)
	dump(reward, "LibaoCommonFunc.createRewardItemNode")
	local newTbl = LibaoCommonFunc.changeRewardToTbl(reward)
	LibaoCommonFunc.createItemInfoNode(baseNode, newTbl, nodeWidth, iconSize, beNum)
end

-- {
-- itemData{
	-- type 0道具,1装备	
	-- itemId 
	-- num
-- } 		必填
-- iconNode 展示icon，必填
-- iconSize icon大小,直接填值，而非cc.size   必填
-- nameLabel 及 numLabel  物品名和数量的label   均可nil
-- nameWithNum 是否名称里面带数量   可为nil
-- beTouch 是否支持触摸函数   可为nil，nil时表示也支持触摸
-- touchParentNode 触摸范围	 可为nil， nil 时无触摸区域限制
function LibaoCommonFunc.createDataItemTouchNode(param)
	local nameLabel = param.nameLabel
	local beTouch = true
	if param.beTouch == false then
		beTouch = false
	end
	LibaoCommonFunc.createItemInfoShow(
		param.itemData, 
		param.iconNode,
		param.iconSize,
		param.nameLabel,
		param.numLabel,
		param.nameWithNum,
		beTouch,
		param.touchParentNode,
		param.touchIcon
		)
end

-- {
-- reward{
	-- type *
	-- value * 
-- } 		必填
-- iconNode 展示icon，必填
-- iconSize icon大小,直接填值，而非cc.size   必填
-- nameLabel 及 numLabel  物品名和数量的label   均可nil
-- nameWithNum 是否名称里面带数量   可为nil
-- beTouch 是否支持触摸函数   可为nil，nil时表示也支持触摸
-- touchParentNode 触摸范围	 可为nil， nil 时无触摸区域限制
-- touchIcon 触摸范围
function LibaoCommonFunc.createRewardItemTouchNode(param)
	local nameLabel = param.nameLabel
	local beTouch = true
	if param.beTouch == false then
		beTouch = false
	end
	local newTbl = LibaoCommonFunc.changeRewardToTbl(param.reward)
	LibaoCommonFunc.createItemInfoShow(
		newTbl,
		param.iconNode,
		param.iconSize,
		param.nameLabel,
		param.numLabel,
		param.nameWithNum,
		beTouch,
		param.touchParentNode,
		param.touchIcon
		)
end

function LibaoCommonFunc.getEquipDescById(equipId)
	local content = nil
	local equipInfo = EquipmentController:getEquipDataById(equipId) or table.find(CCCommonUtilsForLua:getGroupByKey("equipment"),function ( cur )
		return cur.id == equipId
	end)
	if equipInfo then
		for i = 1, 6 do
			local show = equipInfo["show"..i]
			if show then
				local text = getLang(show)
				local num = tonumber(equipInfo["num"..i]) or 0
				local para = string.split(equipInfo["para"..i], "|")
		        if para[1] and num then
		            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
		            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
		            local effectNum = format1 .. string.format("%.2f", num) .. format2
		            text = text.. ":" ..effectNum
		        end
		        if text then
		        	content = content and (content .."\n"..text) or text
		        end
			end
		end
	end

	return content or nil
end

-- 创建带物品数量的icon
function LibaoCommonFunc.createCommonItem(itemData, size, parentNode)
	local baseNode = cc.Node:create()
	-- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    local halfSize = size*0.5
    -- itemkuang:setPosition(cc.p(, halfSize))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, size, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(255, 220, 160))
    numLabel:setPosition(cc.p(halfSize - 10, 20 - halfSize))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)

    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, size - 10, nil, numLabel, nil, parentNode)

    return baseNode
end

function LibaoCommonFunc.getNewShowType0Siz()
	return cc.size(91, 130)
end

return LibaoCommonFunc
