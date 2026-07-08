local CiviMiracleStarNode = class("CiviMiracleStarNode",
	function()
		return cc.Node:create()
	end
)

local CONST_DISTANCE = 140
local STAR_ICON_TAG = 666
local PROPERTY_LV_TAG = 888
local PROPERTY_LVBG_TAG = 8888
local RECOMMEND_NODE = 135246
local RECOMMEND_LABEL_NODE = 123456
local RECOMMEND_BUTTON_NODE = 654321
local GRAY_STAR_EFFECT_TAG = 6868
local NORMAL_STAR_EFFECT_TAG = 8686
local LINE_ANIMATION_TIME = 1
local ANGLE_CONST = 180 / math.pi
local BOTTOM_POS_Y = 0

local NORMAL = 0
local GRAY = 1

local MOVE_ANI_TIME = 0.4

local colorTable = { "huang", "hong", "cheng", "lv", "qing", "lan", "zi" } 
local isNewRender = isNewRender()

local vertShaderByteArray = "\n"..
        "attribute vec4 a_position; \n" ..
        "attribute vec2 a_texCoord; \n" ..
        "attribute vec4 a_color; \n"..
        "#ifdef GL_ES  \n"..
        "varying lowp vec4 v_fragmentColor;\n"..
        "varying mediump vec2 v_texCoord;\n"..
        "#else                      \n" ..
        "varying vec4 v_fragmentColor; \n" ..
        "varying vec2 v_texCoord;  \n"..
        "#endif    \n"..
        "void main() \n"..
        "{\n" ..
        "gl_Position = CC_PMatrix * a_position; \n"..
        "v_fragmentColor = a_color;\n"..
        "v_texCoord = a_texCoord;\n"..
        "}"
 
local flagShaderByteArrayOthers = "#ifdef GL_ES \n" ..
    "precision mediump float; \n" ..
    "#endif \n" ..
    "varying vec4 v_fragmentColor; \n" ..
    "varying vec2 v_texCoord; \n" ..
    "void main(void) \n" ..
    "{ \n" ..
    "vec4 c = texture2D(CC_Texture0, v_texCoord); \n" ..
    "gl_FragColor.rgb = vec3(0.299*c.r + 0.293*c.g + 0.114*c.b); \n"..
    "gl_FragColor.a = c.a; \n"..
    "}"


local flagShaderByteArrayAndroid = "#ifdef GL_ES \n" ..
    "precision mediump float; \n" ..
    "#endif \n" ..
    "varying vec4 v_fragmentColor; \n" ..
    "varying vec2 v_texCoord; \n" ..
    "void main(void) \n" ..
    "{ \n" ..
    "vec4 c = texture2D(CC_Texture0, v_texCoord); \n" ..
    "c.a = texture2D(CC_Texture1, v_texCoord).r; \n" ..
    "gl_FragColor.rgb = vec3(0.299*c.r + 0.293*c.g + 0.114*c.b); \n"..
    "gl_FragColor.a = c.a; \n"..
    "}"

local function SetSpriteGray(sp)
	CCCommonUtilsForLua:call("setSpriteHGray", sp, true)
end

function CiviMiracleStarNode:create(starType)
	local node = CiviMiracleStarNode.new()
	node:initCCB()
	node:initShader()
	node:initEffect()
	if node:initNode(starType) then
		return node
	end
end

function CiviMiracleStarNode:initCCB()
	self.civiManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
	self.civiManager.fullStars()

	if self.civiManager.civiType == 1 then
		Drequire("game.allianceTerritory.civiMiracle.CiviMiracleStarNode_LongYi_ui"):create(self)
	elseif self.civiManager.civiType == 2 then
		Drequire("game.allianceTerritory.civiMiracle.CiviMiracleStarNode_WeiJing_ui"):create(self)
	elseif self.civiManager.civiType == 3 then
		Drequire("game.allianceTerritory.civiMiracle.CiviMiracleStarNode_ZhanGuo_ui"):create(self)
	elseif self.civiManager.civiType == 4 then
		Drequire("game.allianceTerritory.civiMiracle.CiviMiracleStarNode_HuaXia_ui"):create(self)
	end
end

function CiviMiracleStarNode:initShader()
	-- if isNewRender == false then
	-- 	local flagShaderByteArray = isAndroid() and flagShaderByteArrayAndroid or flagShaderByteArrayOthers
	-- 	local glProgram = cc.GLProgram:createWithByteArrays(vertShaderByteArray,flagShaderByteArray)
	-- 	cc.GLProgramCache:getInstance():addGLProgram(glProgram, "civiMiracle_gray")
	-- end
end

function CiviMiracleStarNode:initEffect()
	self.effectPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/CiviMiracleParticle/"

	if self.civiManager.civiType == 1 then
		for index = 1, 8 do
			local effect1 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_lizi2")
			self.ui["m_effectNode" .. index]:addChild(effect1)
		end

		local effect2 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_hu1")
		local effect3 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_hu2")
		self.ui.m_centerNode:addChild(effect2)
		self.ui.m_centerNode:addChild(effect3)
	elseif self.civiManager.civiType == 2 then
		for index = 1, 9 do
			local effect1 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_lizi1")
			self.ui["m_effectNode" .. index]:addChild(effect1)
		end

		local effect2 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_l1")
		local effect3 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_l2")
		self.ui.m_centerNode:addChild(effect2)
		self.ui.m_centerNode:addChild(effect3)
	elseif self.civiManager.civiType == 3 then
		for index = 1, 6 do
			local effect1 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_lizi")
			self.ui["m_effectNode" .. index]:addChild(effect1)
		end

		local effect2 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_f1")
		local effect3 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_f2")
		self.ui.m_centerNode:addChild(effect2)
		self.ui.m_centerNode:addChild(effect3)
	elseif self.civiManager.civiType == 4 then
		for index = 1, 8 do
			local effect1 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_lizi")
			self.ui["m_effectNode" .. index]:addChild(effect1)
		end

		local effect2 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_h1")
		local effect3 = ParticleController:call("createParticleForLua", self.effectPath .. "qiji_fx_2_h2")
		self.ui.m_centerNode:addChild(effect2)
		self.ui.m_centerNode:addChild(effect3)
	end

	-- for _, color in ipairs(colorTable) do
	-- 	local linePath = string.format("qiji_fx_1_%s", color)
	-- 	local lineEffect = ParticleController:call("createParticleForLua", self.effectPath .. linePath)
	-- 	self.ui["m_" .. color .. "LineNode"]:addChild(lineEffect)	
	-- end
end

function CiviMiracleStarNode:initNode(starType)
	CCLoadSprite:call("doResourceByCommonIndex", 105, true)
	CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracle_face")

	if CCCommonUtilsForLua:call("checkBeIphoneX") then BOTTOM_POS_Y = Cocos_iPhoneXBottomSpace end

	local x, y = self.ui.m_starNode:getPosition()
	self.recommendNode = cc.Node:create()
	self.recommendNode:setPosition(x, y)
	self.ui.nodeccb:addChild(self.recommendNode)

	self.starType = starType or ALLIANCE_STAR_TYPE
	self.cmdHelper = require("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper")
	self:fullLines()

	self.lineKeyMap = {}
	self:refreshNode()

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.showBottom = false

	local starBg = string.format("wonder_%d_3_blur.png", self.civiManager.civiType)
	local starBgSp = CCLoadSprite:createSprite(starBg)
	starBgSp:setScale(2.7)
	starBgSp:setOpacity(120)
	self.ui.m_picNode:addChild(starBgSp)

	return true
end

local function getAngleByPos(p1,p2)
    local x = p2.x - p1.x
    local y = p2.y - p1.y
    return 360 - math.atan2(y, x) * ANGLE_CONST
end

function CiviMiracleStarNode:addLine(src, dst, dis, rotation, srcx, srcy)
	local linePath = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", dst, "line")
	linePath = linePath ~= "" and linePath or "BG_star_line_6"
	linePath = linePath .. ".png"
	
	local lineBgKey = src .. "_" .. dst
	if src > dst then lineBgKey = dst .. "_" .. src end

	--防止一条背景线画两次
	if not self.m_lineBgKeys[lineBgKey] then
		local lineNode1 = cc.Node:create()
		lineNode1:setAnchorPoint(ccp(0, 0.5))
		lineNode1:ignoreAnchorPointForPosition(false)
		lineNode1:setRotation(rotation)
		lineNode1:setPosition(srcx, srcy)
		lineNode1:setScaleX(dis / 204)
		self.ui.m_lineNode:addChild(lineNode1)

		local line1 = CCLoadSprite:createSprite(linePath)
		line1:setAnchorPoint(ccp(0, 0.5))
		lineNode1:addChild(line1)
		SetSpriteGray(line1)

		self.m_lineBgKeys[lineBgKey] = lineNode1
	end

	local lineNode2 = cc.Node:create()
	lineNode2:setAnchorPoint(ccp(0, 0.5))
	lineNode2:ignoreAnchorPointForPosition(false)
	lineNode2:setRotation(rotation)
	lineNode2:setPosition(srcx, srcy)
	lineNode2:setScaleX(dis / 204)
	self.ui.m_lineNode:addChild(lineNode2)
	
	local line2 = CCLoadSprite:createSprite(linePath)
	line2:setAnchorPoint(ccp(0, 0.5))
	line2:setVisible(false)
	lineNode2:addChild(line2)


	local lineKey = "m_line" .. src .. "_" .. dst
	if src == "30433100" then lineKey = "m_line" .. dst end
	self.ui[lineKey] = line2
end

function CiviMiracleStarNode:fullLines()
	self.m_lineBgKeys = {}

	local cx, cy = self.ui.m_centerNode:getParent():getPosition()
	local stars = self.civiManager.getStarsByType(self.starType)
	for k, v in ipairs4ScatteredT(stars) do
		local starNode = self.ui["m_starNode" .. k]
		if starNode then
			local parent = starNode:getParent()
			local dx, dy = parent:getPosition()
			local dst = ccp(dx, dy)
			local before = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "before")
			if before == "30433100" then
				local src = ccp(cx, cy)
				local dis = ccpDistance(src, dst)
				local rotation = getAngleByPos(src, dst)
				self:addLine(before, k, dis, rotation, cx, cy)
			else
				local slots = splitString(before, ";")
				for index, value in ipairs(slots) do
					local beforeStar = self.ui["m_starNode" .. value]
					if beforeStar then
						local sx, sy = beforeStar:getParent():getPosition()
						local src = ccp(sx, sy)
						local dis = ccpDistance(src, dst)
						local rotation = getAngleByPos(src, dst)
						self:addLine(value, k, dis, rotation, sx, sy)
					end
				end
			end
		end
	end
end

function CiviMiracleStarNode:refreshNode( )
	local stars = self.civiManager.getStarsByType(self.starType)


	for k, v in ipairs4ScatteredT(stars) do
		local starNode = self.ui["m_starNode" .. k]
		if starNode then
			local parent = starNode:getParent()
			local lvLabel = parent:getChildByTag(PROPERTY_LV_TAG)
			local lvBg = parent:getChildByTag(PROPERTY_LVBG_TAG)
			if not lvLabel then
				lvBg = CCLoadSprite:createSprite("CiviStarLvBg1.png")
				lvBg:setPosition(0, -35)
				lvBg:setScaleX(0.6)
				lvBg:setVisible(true)
				lvBg:setTag(PROPERTY_LVBG_TAG)
				parent:addChild(lvBg)

				lvLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0, 0))
				lvLabel:setPosition(0, -35)
				lvLabel:setVisible(true)
				lvLabel:setTag(PROPERTY_LV_TAG)
				parent:addChild(lvLabel)
			end

			lvLabel:setString(v.lv .. "/" .. v.maxLv)

			self:adRecommendNode(parent, k)

			local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "icon")
			local pType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "type"))
			if icon ~= "" and not starNode:getChildByTag(STAR_ICON_TAG) then
				local icon = CCLoadSprite:createSprite(icon .. ".png")
				icon:setTag(STAR_ICON_TAG)
				starNode:addChild(icon)

				if pType == SOLO_SKILL_STAR then
					CCCommonUtilsForLua:setSpriteMaxSize(icon, 66, false)
				elseif pType == ALLI_SKILL_STAR then
					CCCommonUtilsForLua:setSpriteMaxSize(icon, 68, false)
				end
			end

			self:showLine(k)
		end
	end

	local allPoints = self.civiManager.getAllPoints(self.starType)
	self.ui.m_centerNode:removeChildByTag(PROPERTY_LV_TAG)
	self.ui.m_centerNode:removeChildByTag(PROPERTY_LVBG_TAG)

	local tip = ""
	if self.starType == ALLIANCE_STAR_TYPE then
		tip = getLang("250055") .. "\n" .. CC_CMDITOA(allPoints)
	else
		tip = getLang("250054") .. "\n" .. CC_CMDITOA(allPoints)
	end

	local tipBg =  CCLoadSprite:createSprite("CiviStarLvBg2.png")
	tipBg:setTag(PROPERTY_LVBG_TAG)
	tipBg:setPosition(0, -68)
	tipBg:setScale(0.4, 1.4)
	self.ui.m_centerNode:addChild(tipBg)

	local tipTxt = cc.Label:createWithSystemFont(tip, "Helvetica", 18, cc.size(0, 0))
	tipTxt:setPosition(0, -68)
	tipTxt:setTag(PROPERTY_LV_TAG)
	tipTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	self.ui.m_centerNode:addChild(tipTxt)
end

function CiviMiracleStarNode:adRecommendNode(node, starId)
	local reNode = self.recommendNode:getChildByTag(atoi(starId))
	if not reNode then
		local x, y = node:getPosition()
		reNode = cc.Node:create()
		reNode:setTag(atoi(starId))
		reNode:setPosition(x, y)
		self.recommendNode:addChild(reNode)


		local reBtn = cc.ControlButton:create()
		reBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","BTN_huanganniu.png"), CCControlStateNormal)
		reBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","BTN_huanganniu.png"), CCControlStateHighlighted)
		reBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","CiviStarLvBg2.png"), CCControlStateDisabled)
		reBtn:setPreferredSize(cc.size(210, 56))
		reBtn:setPosition(0, -64)
		reBtn:setScale(0.4, 0.5)
		reBtn:setEnabled(false)
		reBtn:setTag(RECOMMEND_BUTTON_NODE)
		reBtn:addHandleOfControlEvent(function(eventName,sender)
				reBtn:setEnabled(false)
		    	self:recommendStar(starId)
		    end, CCControlEventTouchUpInside)
		reNode:addChild(reBtn)

		local reLabel = cc.Label:createWithSystemFont(getLang("221097"), "Helvetica", 18, cc.size(0, 0))
		reLabel:setPosition(0, -64)
		reLabel:setVisible(true)
		
		reLabel:setTag(RECOMMEND_LABEL_NODE)
		reNode:addChild(reLabel)
	end

	if self.starType == ALLIANCE_STAR_TYPE and self.civiManager.isStarRecommended(starId) then
		reNode:setVisible(true)

		local reBtn = reNode:getChildByTag(RECOMMEND_BUTTON_NODE)
		--reBtn:setOpacity(118)

		local reLabel = reNode:getChildByTag(RECOMMEND_LABEL_NODE)
		reLabel:setColor(cc.c3b(255, 0, 0))
	else
		reNode:setVisible(false)
	end
end

function CiviMiracleStarNode:rmRecommendNode(node)
	if node then node:removeChildByTag(RECOMMEND_LABEL_NODE) end
end

function CiviMiracleStarNode:recommendStar(starId)
	if self.civiManager.isStarRecommended(starId) then
		self.cmdHelper.cancelRecommend(starId)
	else
		self.cmdHelper.recommend(starId)
	end
end

function CiviMiracleStarNode:showLine(id)
	local stars = self.civiManager.getStarsByType(self.starType)
	local star = stars[id]
	if star == nil then return end

	local check 
	check = function(id, base)
		local ret = false
		if atoi(stars[id].lv) > 0 then ret = true end

		if self.starType == SOLO_STAR_TYPE then
			local pType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", id, "type"))
			if ret and pType == ALLI_SKILL_STAR then
				ret = false
				local before = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", id, "before")
				local slots = splitString(before, ";")
				for index = 1, #slots do
					if check(slots[index]) then
						ret = true
						break
					end
				end
			end

			if base and stars[base] and atoi(stars[base].maxLv) == 0 then ret = false end
		end

		return ret
	end

	local before = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", id, "before")
	if before == "30433100" then
		local lineKey = "m_line" .. id
		local line = self.ui[lineKey]
		if line and line:isVisible() == false then
			self:playLineAnimation(line)
			self.lineKeyMap[lineKey] = 1
		end

		local starNode = self.ui["m_starNode" .. id]
		if starNode then
			local parent = starNode:getParent()
			local lvLabel = parent:getChildByTag(PROPERTY_LV_TAG)
			local lvBg = parent:getChildByTag(PROPERTY_LVBG_TAG)
			lvLabel:setVisible(true)
			lvBg:setVisible(true)
		end
	else
		local slots = splitString(before, ";")
		local light = false
		local gray = true
		local hide = false

		for index, value in ipairs(slots) do
			if stars[value] then
				local lineKey = "m_line" .. value .. "_" .. id
				local line = self.ui[lineKey]
				if line then
					if line:isVisible() then
						light = true
						gray = false
					else
						if check(value, id) then
							light = true
							gray = false

							self:playLineAnimation(line)
							self.lineKeyMap[lineKey] = 1
						end
					end
				end
					
				--联盟星盘没点亮的星象个人星盘不显示
				if self.starType == SOLO_STAR_TYPE then	
					if atoi(star.maxLv) == 0 then		
						light = false
						gray = true
						hide = true
					end
				end
 
				--背景线
				local lineBgKey = id .. "_" .. value
				if id > value then lineBgKey = value .. "_" .. id end
				if self.m_lineBgKeys[lineBgKey] then
					--wtf 互相为前置的背景钱有问题 脑壳疼
					if self.starType == SOLO_STAR_TYPE and hide == false then
						local beforeNode = self.ui["m_starNode" .. value]
						local beforeVisible = beforeNode and beforeNode:isVisible() or false
						self.m_lineBgKeys[lineBgKey]:setVisible(beforeVisible)
					else
						self.m_lineBgKeys[lineBgKey]:setVisible(not hide)
					end
				end
			end
		end

		self:addSkillEffect(id, light)
		self:setIconBgGray(id, gray, hide)
	end
end

--新增技能特效
function CiviMiracleStarNode:addSkillEffect(k, light)
	local starNode = self.ui["m_starNode" .. k]
	local starType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "type"))
	if starType == SOLO_SKILL_STAR or starType == ALLI_SKILL_STAR then
		if light then
			local tag = GRAY_STAR_EFFECT_TAG + atoi(k)
			starNode:removeChildByTag(tag) 

			local tag = NORMAL_STAR_EFFECT_TAG + atoi(k)
			if not starNode:getChildByTag(tag) then
				local circle_particle = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "circle_particle")
				local effect = ParticleController:call("createParticleForLua", self.effectPath .. circle_particle)
				effect:setTag(tag)
				starNode:addChild(effect)
			end
		else
			local tag = NORMAL_STAR_EFFECT_TAG + atoi(k)
			starNode:removeChildByTag(tag) 

			local tag = GRAY_STAR_EFFECT_TAG + atoi(k)
			local circle_particle = (starType == 2 and "qiji_fx_3_lizi" or "qiji_fx_4_lizi")
			if not starNode:getChildByTag(tag) then
				local effect = ParticleController:call("createParticleForLua", self.effectPath .. circle_particle)
				effect:setTag(tag)
				starNode:addChild(effect)
			end
		end
	end
end

--点亮或置灰图标背景
function CiviMiracleStarNode:setIconBgGray(id, gray, hide)
	if self.ui["m_starBg" .. id] then
		if gray then
			SetSpriteGray(self.ui["m_starBg" .. id])
		else
			CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_starBg" .. id], false)
		end

		self.ui["m_starBg" .. id]:setVisible(not hide)
	end
	local starNode = self.ui["m_starNode" .. id]
	if starNode then
		local icon = starNode:getChildByTag(STAR_ICON_TAG)
		local parent = starNode:getParent()
		local lvLabel = parent:getChildByTag(PROPERTY_LV_TAG)
		local lvBg = parent:getChildByTag(PROPERTY_LVBG_TAG)

		if icon then
			if gray then
				SetSpriteGray(icon)
			else
				CCCommonUtilsForLua:call("setSpriteGray", icon, false)
			end
		end

		starNode:setVisible(not hide)
		lvLabel:setVisible(not hide)
		lvBg:setVisible(not hide)
	end
end

--线条动画
function CiviMiracleStarNode:playLineAnimation(line)
	line:setScaleX(0)
	line:setVisible(true)
	
	local scaleTo = cc.ScaleTo:create(LINE_ANIMATION_TIME, 1)
	line:stopAllActions()
	line:runAction(scaleTo)
end

function CiviMiracleStarNode:resetStar( )
	if self.starType == SOLO_STAR_TYPE then
		self:hideLineAndBottom()
		self:refreshNode()
	end
end

function CiviMiracleStarNode:setType(starType)
	self.starType = starType
	self:refreshNode()
end

function CiviMiracleStarNode:setBottomNode(bottomNode)
	self.m_bottomNode = bottomNode
	self.m_bottomNode:setPositionY(-CONST_DISTANCE)
end

function CiviMiracleStarNode:getBottomNode()
	return self.m_bottomNode
end

function CiviMiracleStarNode:onEnter( ... )
	local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
	
	local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)
		imscene:call("hideBuildBtnView")

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)
		wrdScene:call("closeCurrentTile")

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local function callback1(param) self:refreshNode(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "civiMiracle.refreshStar")

	local function callback2() self:resetStar() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "civiMiracle.resetStar")
	
end

function CiviMiracleStarNode:onExit( ... )
	local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
	
	local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", false)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.refreshStar")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.resetStar")  
end

function CiviMiracleStarNode:onTouchBegan(x, y)
	if self:isVisible() == false then return false end

	if self.hand then 
		self.hand:removeFromParent()
		self.hand = nil 
	end

	self.touchInSkill = false
	self.touchInCenter = false
	self.touchId = nil

	if isTouchInside(self.ui.m_centerBg, x, y) then
		self.touchInCenter = true
	else
		local stars = self.civiManager.getStarsByType(self.starType)
		for k, v in pairs(stars) do
			local bg = self.ui["m_starBg" .. k]
			if isTouchInside(bg, x, y) then
				self.touchInSkill = bg:isVisible()
				self.touchId = k
				break
			end
		end
	end

	self.m_touchPoint = ccp(x, y)
	self.m_touchTimeS = GlobalData:call("getTimeStamp")
	return true
end

function CiviMiracleStarNode:onTouchMoved(x, y)
	if self.showBottom then
		self.showBottom = false
		local bx = self.m_bottomNode:getPositionX()
		local dst = ccp(bx, -CONST_DISTANCE)
		local moveBy = cc.MoveTo:create(MOVE_ANI_TIME, dst)
		local ease = cc.EaseExponentialOut:create(moveBy)
		local function check() self:checkMiracleShow() end
		local func = cc.CallFunc:create(check)
		local seq = cc.Sequence:create(ease, func)
		self.m_bottomNode:stopAllActions()
		self.m_bottomNode:runAction(seq)
	end
	self:showSelect()
	self:checkMiracleShow()
end

function CiviMiracleStarNode:onTouchEnded(x, y)
	local timePass = GlobalData:call("getTimeStamp") - self.m_touchTimeS
	local bx = self.m_bottomNode:getPositionX()
	local dst = ccp(bx, -CONST_DISTANCE)
	local moveDis = ccpDistance(self.m_touchPoint, ccp(x, y))
	if moveDis > 20 or timePass > 1 then 
		dst = ccp(bx, -CONST_DISTANCE)
		self.showBottom = false
		self.touchId = nil
	else
		if self.touchInSkill then
			dst = ccp(bx, BOTTOM_POS_Y)
			self.showBottom = true
			self.m_bottomNode:setPositionY(-CONST_DISTANCE)
			self.m_bottomNode:setStarTypeAndId(self.starType, self.touchId)
			self.m_bottomNode:setMiracleNodeVisible(false)
		else
			dst = ccp(bx, -CONST_DISTANCE)
			self.showBottom = false
			self.touchId = nil

			if self.touchInCenter and self.starType == SOLO_STAR_TYPE then
				local view = Drequire("game.allianceTerritory.civiMiracle.StarOverallView"):create()
				PopupViewController:addPopupView(view)
			end
		end
	end
	local moveBy = cc.MoveTo:create(MOVE_ANI_TIME, dst)
	local ease = cc.EaseExponentialOut:create(moveBy)
	local function check() self:checkMiracleShow() end
	local func = cc.CallFunc:create(check)
	local seq = cc.Sequence:create(ease, func)
	self.m_bottomNode:stopAllActions()
	self.m_bottomNode:runAction(seq)
	self:showSelect(self.touchId)
end

function CiviMiracleStarNode:checkMiracleShow()
	local posY = self.m_bottomNode:getPositionY()
	if math.abs(posY) == CONST_DISTANCE then
		self.m_bottomNode:setMiracleNodeVisible(true)
	end
end

local DISTANCE1 = 39
local DISTANCE2 = 46
local DISTANCE3 = 56
local DISTANCE4 = 5
local ANITIME = 0.4

function CiviMiracleStarNode:showSelect(id)
	if not self.upSelecSp then
		self.upSelecSp = CCLoadSprite:createSprite("BG_star_arrow.png")
		self.ui.m_starNode:addChild(self.upSelecSp)
	end

	if not self.downSelectSp then
		self.downSelectSp = CCLoadSprite:createSprite("BG_star_arrow.png")
		self.downSelectSp:setRotation(180)
		self.ui.m_starNode:addChild(self.downSelectSp)
	end

	if not self.leftSelectSp then
		self.leftSelectSp = CCLoadSprite:createSprite("BG_star_arrow.png")
		self.leftSelectSp:setRotation(270)
		self.ui.m_starNode:addChild(self.leftSelectSp)
	end

	if not self.rightSelectSp then
		self.rightSelectSp = CCLoadSprite:createSprite("BG_star_arrow.png")
		self.rightSelectSp:setRotation(90)
		self.ui.m_starNode:addChild(self.rightSelectSp)
	end

	self.upSelecSp:setVisible(false)
	self.downSelectSp:setVisible(false)
	self.leftSelectSp:setVisible(false)
	self.rightSelectSp:setVisible(false)

	self:hideLastReNode()

	if id then
		local starNode = self.ui["m_starNode" .. id]
		if starNode then
			self.upSelecSp:setVisible(true)
			self.downSelectSp:setVisible(true)
			self.leftSelectSp:setVisible(true)
			self.rightSelectSp:setVisible(true)
			self.upSelecSp:stopAllActions()
			self.downSelectSp:stopAllActions()
			self.leftSelectSp:stopAllActions()
			self.rightSelectSp:stopAllActions()

			local parent = starNode:getParent()
			local baseX, baseY = parent:getPosition()
			local pType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", id, "type"))
			local distance = DISTANCE1
			if pType == SOLO_SKILL_STAR then
				distance = DISTANCE2
			elseif pType == ALLI_SKILL_STAR then
				distance = DISTANCE3
			end

			self.upSelecSp:setPosition(baseX, baseY + distance)
			self.downSelectSp:setPosition(baseX, baseY - distance)
			self.leftSelectSp:setPosition(baseX - distance, baseY)
			self.rightSelectSp:setPosition(baseX + distance, baseY)

			local function createAni(x, y)
				local move1 = cc.MoveBy:create(ANITIME, ccp(x, y))
				local move2 = cc.MoveBy:create(ANITIME, ccp(-x, -y))
				local seq = cc.Sequence:create(move1, move2)
				return cc.RepeatForever:create(seq)
			end 

			self.upSelecSp:runAction(createAni(0, DISTANCE4))
			self.downSelectSp:runAction(createAni(0, -DISTANCE4))
			self.leftSelectSp:runAction(createAni(-DISTANCE4, 0))
			self.rightSelectSp:runAction(createAni(DISTANCE4, 0))

			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		    local allianceInfo = playerInfo:getProperty("allianceInfo")
		    local rank = allianceInfo:getProperty("rank")

		    if self.starType == ALLIANCE_STAR_TYPE and rank >= 4 then
		    	self.reStarId = id
				self.reNode = self.recommendNode:getChildByTag(atoi(id))
				if self.reNode then
					local reBtn = self.reNode:getChildByTag(RECOMMEND_BUTTON_NODE)
					local reLabel = self.reNode:getChildByTag(RECOMMEND_LABEL_NODE)

					if self.civiManager.isStarRecommended(id) then
						self.reNode:setVisible(true)
						reLabel:setString(getLang("221098"))
						reLabel:setColor(cc.c3b(255, 255, 255))
						reBtn:setEnabled(true)
						reBtn:setOpacity(255)
					else
						if self.civiManager.isCanRecommended() then
							self.reNode:setVisible(true)
							reLabel:setString(getLang("221097"))
							reLabel:setColor(cc.c3b(255, 255, 255))
							reBtn:setEnabled(true)
							reBtn:setOpacity(255)
						else
							self.reNode:setVisible(false)
						end
					end
				end
			end
		end		
	end
end

function CiviMiracleStarNode:hideLastReNode( ... )
	if self.reNode and self.reStarId then
		local reBtn = self.reNode:getChildByTag(RECOMMEND_BUTTON_NODE)
		local reLabel = self.reNode:getChildByTag(RECOMMEND_LABEL_NODE)

		if self.civiManager.isStarRecommended(self.reStarId) then
			self.reNode:setVisible(true)
			reLabel:setString(getLang("221097"))
			reLabel:setColor(cc.c3b(255, 0, 0))
			reBtn:setEnabled(false)
			--reBtn:setOpacity(118)
		else
			self.reNode:setVisible(false)
		end
		self.reNode = nil
		self.reStarId = nil
	end
end

function CiviMiracleStarNode:popupStar(id)
	local dst = ccp(bx, BOTTOM_POS_Y)
	self.showBottom = true
	self.m_bottomNode:setPositionY(-CONST_DISTANCE)
	self.m_bottomNode:setStarTypeAndId(self.starType, id)
	local moveBy = cc.MoveTo:create(MOVE_ANI_TIME, dst)
	local ease = cc.EaseExponentialOut:create(moveBy)
	local function check() self:checkMiracleShow() end
	local func = cc.CallFunc:create(check)
	local seq = cc.Sequence:create(ease, func)
	self.m_bottomNode:stopAllActions()
	self.m_bottomNode:runAction(seq)
	self.m_bottomNode:setMiracleNodeVisible(false)
end

function CiviMiracleStarNode:hideLineAndBottom()
	for k, v in pairs(self.lineKeyMap) do
		local line = self.ui[k]
		if line then line:setVisible(false) end
	end

	self.showBottom = false
	local bx = self.m_bottomNode:getPositionX()
	local dst = ccp(bx, -CONST_DISTANCE)
	local moveBy = cc.MoveTo:create(MOVE_ANI_TIME, dst)
	local ease = cc.EaseExponentialOut:create(moveBy)
	self.m_bottomNode:stopAllActions()
	self.m_bottomNode:runAction(ease)
	self.m_bottomNode:setMiracleNodeVisible(false)
	if self.hand then 
		self.hand:removeFromParent()
		self.hand = nil 
	end
end

function CiviMiracleStarNode:setMiracleNodeVisible(isVisible)
	if self.m_bottomNode then
		self.m_bottomNode:setMiracleNodeVisible(isVisible)
	end
end

function CiviMiracleStarNode:showHand()
	self.m_bottomNode:setPositionY(-CONST_DISTANCE)
	self.m_bottomNode:setMiracleNodeVisible(true)
	if self.hand then return end
	self.hand = self.m_bottomNode:showHand()
end

return CiviMiracleStarNode