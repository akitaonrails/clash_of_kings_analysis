NewNpc = class("NewNpc", function()
        return cc.Layer:create() 
    end
)
NewNpc.__index = NewNpc

local refreshTime = 60 * 30
------------------------------------------ NewNpc Start --------------------------------------------
function NewNpc:create()
    local view = NewNpc.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function NewNpc:initView()
	--动态路径
	local utils = cc.FileUtils:getInstance()
	local wpath = utils:getWritablePath()
	local dpath = wpath .. "dresource/"
	if DynamicResourceController2:call("checkDynamicResource", "Npc_Angel_face") == true then
		local json = dpath .. "Npc_Angel_face.json"
		local atlas = dpath .. "sk_Npc_Angel_face.atlas"
		if utils:isFileExist(json) and utils:isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if nil ~= animationObj then
				animationObj:setToSetupPose()
			    animationObj:setAnimation(0, "dj", true)
			    animationObj:setScaleX(-1)
				self:addChild(animationObj)
			end
		end
	end

	--宝箱点击区域
    self.touchnode = cc.Node:create()
    self.touchnode:setAnchorPoint(0.5, 0)
    self.touchnode:setContentSize(150, 150)
    self.touchnode:setPositionY(125)
    self:addChild(self.touchnode)

    --天使点击区域
    self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0)
    self.touchnodeAngel:setContentSize(180, 180)
    -- self.touchnodeAngel:setPositionY(125)
    self:addChild(self.touchnodeAngel)

    self.m_nodeBtn = cc.Node:create()
    self.m_nodeBtn:setVisible(false)
    self:addChild(self.m_nodeBtn)

    self.btn = CCLoadSprite:call("createSprite", "but_03.png")
    self.btn:setAnchorPoint(cc.p(0.5, 0))
    self.btn:setPositionY(125)
    self.m_nodeBtn:addChild(self.btn)
    self.btn:setScale(1.5)

    local iconName = "daily_shortmen.png"
    local iconSpr = CCLoadSprite:createSprite(iconName)
    if iconSpr then
    	iconSpr:setPositionY(180)
    	iconSpr:setAnchorPoint(0.5,0)
    	self.m_nodeBtn:addChild(iconSpr)
    	iconSpr:setScale(0.8)
    end
    self.btn:setVisible(true)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(true)

	self:setLocalZOrder(10000)
	self:setPosition(cc.p(700,700))

	self:init3DModel()
	
    return true
end

function NewNpc:onEnter(  )
end

function NewNpc:onExit(  )
end

function NewNpc:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.touchnode, x, y) and self.btn:isVisible() == true then
		return true
	end
	return false
end

function NewNpc:onTouchEnded( x, y )
	self.m_nodeBtn:setVisible(false)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if (cc.pGetDistance(self.startTouchPt, cc.p(x, y))<= 10) then
		if self:checkCanOpenActivity() then
			-- local lua_path = "game.CommonPopup.GoldBoxView"
			 --    package.loaded[lua_path] = nil
			 --    local view = require(lua_path):create("57153")
			 --    PopupViewController:addPopupInView(view)
			 LuaController:flyHint("","","fubin1")
		else
			LuaController:flyHint("","","fubin2")
			-- LuaController:flyHint("","",getLang("105801"))
		end
	end
end

function NewNpc:checkCanOpenActivity(  )
	return true
end

function NewNpc:init3DModel()
    local modelName = "neichenglong"
    local packageName = ""
    local textureName = "neichenglong"
    self.m_3dModel = IF3DModelForUI:call("create", modelName, "neichenglong", "daiji", 640)
    self.m_3dModel:call("setTexture", DragonController:call("getDragon3DTexture", packageName, textureName))
    self.m_3dModel:call("UseLight", true)
    local sprite3D = self.m_3dModel:call("GetModel")
    if sprite3D ~= nil then
        sprite3D:call("setRotation3D", cc.vec3(-10,200,0))
    end
    self.m_3dModel:setPosition(cc.p(0, 0))
    self:addChild(self.m_3dModel)
end

return NewNpc





