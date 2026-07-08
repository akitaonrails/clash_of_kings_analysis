local EquipmentInfoNode = class("EquipmentInfoNode",
	function() 
		return cc.Layer:create()
	end
)

local EquipmentRankCtl = require("game.equipment.EquipRank.EquipmentRankController").getInstance()

function EquipmentInfoNode:create()
	local view = EquipmentInfoNode.new()
	Drequire("game.equipment.EquipRank.EquipmentInfoNode_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function EquipmentInfoNode:initView()
	self.ui.m_head:removeAllChildren()

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
	local info_picfraId = playerInfo:getProperty("picfraId")
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
	self.ui.m_head:addChild(headIcon)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	-- 获取玩家所有装备的 uuid
	local myEquipTab = {}
	local function func(info)
		myEquipTab[#myEquipTab + 1] = info:call("getUuid")
	end
	local handler = luaRegisterHandler(func)
	EquipmentController:call("dumpMyEquipsForLua", handler)

	-- 计算玩家各品质(颜色)装备的数量
	local colorTab = {}
	for i = 1, #myEquipTab do
		local info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", myEquipTab[i])
		if info then
			local color = info:call("getColor")
			if not colorTab[color] then
				colorTab[color] = 1
			else
				colorTab[color] = colorTab[color] + 1
			end
		end
	end

	for i = 1, 6 do
		if colorTab[6 - i] then
			self.ui["m_colorNum_" .. i]:setString(tostring(colorTab[6 - i]))
		else
			self.ui["m_colorNum_" .. i]:setString("0")
		end
	end

	-- 计算玩家装备的战力
	local myEquipPowerTab = {}
	for _, v in pairs(myEquipTab) do
		local power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", v)
		myEquipPowerTab[v] = power
	end
	-- 根据战力降序排序装备
	table.sort(myEquipTab, function (data1, data2)
		return myEquipPowerTab[data1] > myEquipPowerTab[data2]
	end)
	-- 挑选玩家各部位最高战力的装备
	self.m_siteTab = {}
	for i = 1, #myEquipTab do
		local info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", myEquipTab[i])
		if info then
			local site = info:call("getSite")
			-- 因为装备已按战力降序排序, 所以如果已找到过该部位的装备, 其战力必然比当前的高
			if not self.m_siteTab[site] then
				self.m_siteTab[site] = myEquipTab[i]
			end
		end
	end

	for i = 1, 6 do
		self.ui["m_equipNode" .. i]:removeAllChildren()
		if self.m_siteTab[i - 1] then
			--【Awen】lua装备图标
			if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
				self.ui["m_equipBG" .. i]:setVisible(false)
				Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(self.ui["m_equipNode" .. i], {eUuid=self.m_siteTab[i - 1], size=94, board=1})
			else
				local info = EquipmentController:call("getMyEquipInfoByUuid", self.m_siteTab[i - 1])
				if info then
					local picPath = CCCommonUtilsForLua:call("getIcon", CC_ITOA(info:call("getEquipId")))
					local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", info:call("getColor"))
					local iconBg = CCLoadSprite:call("createSprite", bgPath)
					local pic = CCLoadSprite:call("createSprite", picPath, CCLoadSpriteType.CCLoadSpriteType_GOODS)
					CCCommonUtilsForLua:call("setSpriteMaxSize", iconBg, 94, true)
					CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 94, true)
					self.ui["m_equipNode" .. i]:addChild(iconBg)
					self.ui["m_equipNode" .. i]:addChild(pic)
				end
			end
			self.ui["m_equipLabel" .. i]:setString(CC_CMDITOA(myEquipPowerTab[self.m_siteTab[i - 1]]))
		else
			self.ui["m_equipLabel" .. i]:setString("")
		end
	end

	self:updateUI()
	self:updateEquipState()

	return true
end

function EquipmentInfoNode:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_EQUIPMENT_RANK_DATA")
	-- 玩家装备或写下装备时更新装备穿戴状态
	local function callback2() self:updateEquipState() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "equip.puton.msg")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "equip.takeoff.msg")
end

function EquipmentInfoNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_EQUIPMENT_RANK_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.puton.msg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.takeoff.msg")
end

function EquipmentInfoNode:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function EquipmentInfoNode:onTouchEnded(x, y)
	local allUuids = ""
	for i = 1, 6 do
		if self.m_siteTab[i - 1] then
			if i == 1 then
				allUuids = self.m_siteTab[i - 1]
			else
				allUuids = string.format("%s:%s", allUuids, self.m_siteTab[i - 1])
			end
		end
	end

	for i = 1, 6 do
		if isTouchInside(self.ui["m_equipBG" .. i], x, y) and ccpSquareDistance(ccp(x, y), self.m_touchPoint) < 100 then
			if self.m_siteTab[i - 1] then
				local data = { eUuid = self.m_siteTab[i - 1], allEquipIds = allUuids }
                if CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new")  then
                    local view = Drequire("game.equipment.gem.EquipmentGemEquipInfoView_v2025"):create(data)
                    PopupViewController:addPopupInView(view)
                else
                    local view = Drequire("game.equipment.gem.EquipmentGemEquipInfoView"):create(data)
                    PopupViewController:addPopupInView(view)    
                end
			end
			break
		end
	end
end

function EquipmentInfoNode:updateUI()
	self.ui.m_rank:setString(getLang("221103", tostring(EquipmentRankCtl.m_myRankNum)))
	self.ui.m_combatPower:setString(getLang("221104", CC_CMDITOA(EquipmentRankCtl.m_equipPower)))
	self.ui.m_lordPower:setString(getLang("221105", CC_CMDITOA(EquipmentRankCtl.m_userEquipPower)))
	self.ui.m_heroPower:setString(getLang("221106", CC_CMDITOA(EquipmentRankCtl.m_heroEquipPower)))
end

function EquipmentInfoNode:updateEquipState()
	for i = 1, 6 do
		local equipStateTag = 229
		self.ui["m_equipNode" .. i]:removeChildByTag(equipStateTag)
		if self.m_siteTab[i - 1] then
			local info = EquipmentController:call("getMyEquipInfoByUuid", self.m_siteTab[i - 1])
			if info and info:call("getBeOn") then
				local stateNode = cc.Node:create()
				--【Awen】lua装备图标
				if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
					stateNode:setPosition(cc.p(-30, -30))
				else
					stateNode:setPosition(cc.p(30, -30))
				end
				stateNode:setTag(equipStateTag)
				self.ui["m_equipNode" .. i]:addChild(stateNode)
				local heroId = info:call("getHeroId")
				if heroId == "" then
					local icon = CCLoadSprite:call("createSprite", "green_yes.png")
					CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 40, true)
					stateNode:addChild(icon)
				else
					local icon = CCLoadSprite:call("createSprite", "flag_box.png")
					CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 40, true)
					stateNode:addChild(icon)
					local picPath = CCCommonUtilsForLua:call("getPropById", heroId, "pic") .. ".png"
					local sf = CCLoadSprite:call("getSF", picPath)
					if not sf then
						picPath = "hero_head_1.png"
					end
					local pic = CCLoadSprite:call("createSprite", picPath)
					CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 32, true)
					stateNode:addChild(pic)
				end
			end
		end
	end
end

return EquipmentInfoNode