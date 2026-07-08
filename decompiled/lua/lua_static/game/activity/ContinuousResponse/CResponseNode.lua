local isPlayAction = false 

local CResponseNode = class("CResponseNode", function()
    return cc.Layer:create()
end)

function CResponseNode:create(view, params)
	local view = CResponseNode.new()
	Drequire("game.activity.ContinuousResponse.CResponseNode_ui"):create(view)
    view:initView(view, params)
	return view
end

function CResponseNode:ctor()
end

function CResponseNode:initView(view, params)
	self.m_init = false
	local key = "long_press_operation_3"
	if params.key then
		key = params.key
	end
	if not CCCommonUtilsForLua:isFunOpenByKey(key) then 
		return
	end 
	self.m_init = true
	local data = {}
	data.continuou_data = {}
	data.longPress_data = {}
	data.moduleType = params.moduleType
	data.jumpCheckCD = params.jumpCheckCD
	data.clickBtn = params.clickBtn
	data.dsTime = params.dsTime
	if params.key then
		data.key = params.key
	end
	if params.key2 then
		data.key2 = params.key2
	end
	if params.tipOffset then
		data.continuou_data.offest = params.tipOffset
	end
	data.obj = view
	data.longPress_data.requestCallback = function()
		if self.upgrading then 
			return 
		end
		if params.canRequest and params.canRequest() then
			if params.requestFun() then
				self.upgrading = true
				isPlayAction = true
			else
				self.mCResponse.m_touchIdx = 0
			end
		else
			self.mCResponse.m_touchIdx = 0
		end
	end
	self.mCResponse = Drequire("game.activity.ContinuousResponse.CResponseHandler"):create(data)
	self.m_params = params

	registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function CResponseNode:onResponse(array, jumpPlayAction)
	if isPlayAction or jumpPlayAction then 
		self:showLight(array)
		isPlayAction = false
	end

	if not self.m_init then
		return
	end
	self.upgrading = false
end

function CResponseNode:showLight(array)
	for index, value in ipairs(array) do
		CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,value,false,false,CResponseManager:getInstance():getCenterPos(value))
	end
end

function CResponseNode:onEnter()
	self:onCResponseFunction("onEnter")
end

function CResponseNode:onExit()
	self:onCResponseFunction("onExit")
end

function CResponseNode:onCResponseFunction(name)
	if not self.m_init then
		return
	end
	if  self.mCResponse  then
		if self.mCResponse[name] then 
			self.mCResponse[name](self.mCResponse)
		end 
	end 
end

function CResponseNode:onTouchBegan( x, y )
	if not self.m_init then
		return
	end
	if self.m_params.clickBtn:isEnabled() and  isTouchInside(self.m_params.clickBtn, x, y) then 
		self:onCResponseFunction("openCResponseHandler")
	end
	return true
end

function CResponseNode:onTouchEnded( x, y)
	if not self.m_init then
		return
	end
	if self.m_params.clickBtn:isEnabled() and  isTouchInside(self.m_params.clickBtn, x, y) then 
		self:onCResponseFunction("refreshClickNum")
	end
	self:onCResponseFunction("closeCResponseHandler")
end

return CResponseNode