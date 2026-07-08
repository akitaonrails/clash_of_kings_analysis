local EggRhexisEggCell = class("EggRhexisEggCell")

EggRhexisEggCell.__index = EggRhexisEggCell
local EggRhexisEggCell = class("EggRhexisEggCell", 
	function()
		return cc.Layer:create()
	end
)

function EggRhexisEggCell:create(egg_data,index,parent)
	local view = EggRhexisEggCell.new()
	Drequire("game.eggRhexis.EggRhexisEggCell_ui"):create(view,1)
	if view:initView(egg_data,index,parent) == true then
		return view
	end
end

function EggRhexisEggCell:initView(egg_data,index,parent)
	self.m_parent_view = parent
	self.m_is_open = false
	self.m_index   = index
	local scale    = 0.5
	self.m_eggId   = tostring(egg_data.id)
	self.m_data    = EggController:getInstance():getEggDataBy(egg_data.type)
	self.m_type    = egg_data.type
	self.m_isBusy  = false
	self.m_record_choose = false
	local pic_name = self.m_data.pic
	--加载蛋资源
	self.m_icon = CCLoadSprite:call("createSprite", pic_name)
	if self.m_icon then 
		self.ui.m_egg1Node:addChild(self.m_icon)
		self.m_icon:setScale(scale)
	end
		--这里蛋碎了
	if egg_data ~= nil and tonumber(egg_data.state) ~= 0 then 
		self:setIconBroken()
	end
	
	local bottom = CCLoadSprite:call("createSprite","eggBottom.png")
	if bottom ~= nil then 
		self.ui.m_pedestalNode:addChild(bottom)
	end
	local size = self.m_icon:getContentSize()
	self:setContentSize(size.width * scale,size.height * scale)
	self:initTouch()
	return true
end

function EggRhexisEggCell:initTouch( ... )
	self.m_cancel_touch = false
local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self.m_cancel_touch  = true 
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.m_isFree = true
end

function EggRhexisEggCell:onEnter() 
 	local function onEggSmashingCallBack( ref )
           local tbl   = dictToLuaTable(ref)
           local index =  tbl.infoDic.pos

           	if tonumber(index) ~= tonumber(self.m_index) then
          		return
      		end
          	self.m_reward   =  tbl.reward
			self.m_multiple  =  tbl.multiple
          	if self.m_reward == nil then 
          		self.m_reward = {}
          	end 
      		
      		self:makeHamerAni()
    end
    local handler = self:registerHandler(onEggSmashingCallBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_SMASHING_EGG")

    local function onSmashingAll( ref )
    	self.m_is_open = true
    end
    local handler2 = self:registerHandler(onSmashingAll)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2,"MSG_SMASHING_EGG_ALL") 

    local function removeBuff( )
      	self:removeBuff()
    end
    local handler3 = self:registerHandler(removeBuff)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3,"MSG_REMOVE_BUFF") 
    --移除buff 效果
end

function EggRhexisEggCell:removeBuff(  )
	if self.p_node ~= nil then 
    		self.p_node:removeAllChildren()
    end
end

function EggRhexisEggCell:playReward()
	local rwdArr = luaToArray(self.m_reward)
	if rwdArr ~= nil then 
        PortActController:call("flyReward", rwdArr, true)
        RewardController:call("retReward", rwdArr)
 		if self.m_multiple == nil or tonumber(self.m_multiple) < 1 then 
    		CCSafeNotificationCenter:postNotification("MSG_REMOVE_BUFF")
    	end
    end
end

function EggRhexisEggCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SMASHING_EGG")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SMASHING_EGG_ALL")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REMOVE_BUFF")
end

function  EggRhexisEggCell:onTouchBegan( x,y )
	if touchInside(self, x, y) == true  and self.m_is_open == false then 
		local scale    = 0.5
		self.m_icon:setScale(scale)
		local scale_factor = 0.9 
		local scaleTo = cc.ScaleTo:create(0.1,scale * scale_factor)
		scaleTo:setTag(1234)
		if self.m_icon:getActionByTag(1234) == nil then 
			self.m_icon:runAction(scaleTo)
		end
		self.m_cancel_touch = false
		return true 
	end
	return false
end

function EggRhexisEggCell:onTouchEnded( x,y )
	if  self.m_cancel_touch then 
		return
	end
	self.m_outof_gold = false
	local text = _lang_1("175417",EggController:getInstance():getGoldCost())
	self.m_gold = GlobalDataCtr.getPlayerGold()
	if tonumber(self.m_gold) < tonumber(EggController:getInstance():getGoldCost()) then 
		text = _lang("104912")
		self.m_outof_gold = true
	end

	local function confirmFunc()
		if self.m_outof_gold == false then 
			self:kickEggOperate()
			self.m_record_choose = true
		end
	end
	if tonumber(EggController:getInstance():getFreeTime()) <= 0 and  EggController:getInstance().m_show_conform == true then 
		YesNoDialog:show(text, confirmFunc)
		EggController:getInstance().m_show_conform  = false
	else
		self:kickEggOperate()
	end
end


function EggRhexisEggCell:kickEggOperate()
	if self.m_in_progress == true  then 
		return 
	end 
	local scale_factor = 1.112 
	local scale = self.m_icon:getScale()
	local scaleTo = cc.ScaleTo:create(0.1,scale * scale_factor)
	scaleTo:setTag(4321)
	if self.m_icon:getActionByTag(4321) == nil then 
		self.m_icon:runAction(scaleTo)
	end

	if self.m_is_open == true  then 
		MyPrint("EggRhexisEggCell is opened id = ",self.m_eggId)
		return 
	end
	local command = require("game.command.EggSmashingCmd"):create(self.m_index )
	command:send()
	GameController:call("showWaitInterface", self.m_icon)
	self.m_cancel_touch = false
	self.m_in_progress = true
end

function EggRhexisEggCell:addHammerEffect(delay_time)
	--添加特效
	local delay = cc.DelayTime:create(delay_time)
	local function callback() 
		self:makeHamerAni()
    end
    call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(delay, call)
    self:runAction(sequence)
end

function EggRhexisEggCell:setIconBroken()
	self.m_is_open = true
	local scale = 0.4
	icon_break = self.m_data.break_01
	local posx,posy = self.m_icon:getPosition()
	self.m_icon:setSpriteFrame(icon_break)
	self.m_icon:setRotation(-90)
	self.m_icon:setScale(scale)
	self.m_icon:setPositionY(posy- 10)
	
	
	local particle_index = 0
	if self.m_reward == nil then 
		return 
	elseif #self.m_reward == 0 then 
		particle_index = 1
	elseif #self.m_reward  <=2 then 
		particle_index = 2
	elseif #self.m_reward  >= 4 then 
		particle_index = 3
	end 

	local str = string.format("zadantx_%d", particle_index )
	for i = 1, 3, 1 do		
			local particle = ParticleController:call("createParticle", str)
			self.m_icon:addChild(particle,65536)
			local size = self.m_icon:getContentSize()
			particle:setPosition(cc.p(size.width/2 + 30 + i * 20,size.height/2 + 50))
	end
    if self.m_multiple == nil or tonumber(self.m_multiple)<=1 then 
      	return  
    end
    local label = string.format("X%d",self.m_multiple)
  	local node = self.ui.m_pLabelTTF36:getParent()
	self.p_node = CCNode:create()
	node:addChild(self.p_node)
	local str = string.format("BreakEgg%d", self.m_multiple )
	local particle = ParticleController:call("createParticle", str)
	node:addChild(particle,65536)
	particle:setPosition(self.ui.m_pLabelTTF36:getPosition())

	local x_file = {"zadantx_4a","zadantx_4b","zadantx_4c"}
	if tonumber( self.m_multiple) == 5 then 
		x_file = {"zadantx_5a","zadantx_5b","zadantx_5c"}
	end
	for k,v in pairs(x_file) do 
		local file = tostring(v)
		local particle = ParticleController:call("createParticle", file)
		self.p_node:addChild(particle,65536)
		particle:setPosition(self.ui.m_pLabelTTF36:getPosition())
	end
end

function EggRhexisEggCell:makeHamerAni( )
	local size = self.m_icon:getContentSize()
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local ani_name = "hammer2_"
	-- local dpath = "General/"
	local json  ="Spine/other/zadan.json"
	local atlas = dpath .. "GoldEggHammer.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("EggRhexisEggCell animationObj added is ok ani_name  ",ani_name)
		self:addChild(self.animationObj,65535)
		self.animationObj:setAnimation(0,ani_name,false)
		-- self.animationObj:setPosition(ccp(size.width/2,0))
		self.animationObj:setScale(0.18 )
		self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
		self.animationObj:setPosition(cc.p(50,-30 ))
    	-- self.animationObj:setAnchorPoint(cc.p(0.3,0.2))
	end

	local dt = 0.2
	local hammer = CCLoadSprite:call("createSprite","tile_pop_icon23.png")
	local rt1 = cc.RotateTo:create(0.1,-30)
	local rt2 = cc.RotateTo:create(0.1,-60)
	local rt3 = cc.RotateTo:create(0.1,-70)

	local delay = cc.DelayTime:create(1)
	local function callback() 
		-- MyPrint("EggRhexisEggCell: callback")
		-- self:setIconBroken()
		-- self:playReward()
    end

    local function callBack2( ... )
    	hammer:removeFromParent()
    end
    call = cc.CallFunc:create(callback)
    call2 = cc.CallFunc:create(callBack2)
    -- local sequence = cc.Sequence:create(rt1,rt2,rt3,call,call2)
    local sequence = cc.Sequence:create(delay,call)
    self:runAction(sequence)
end

function EggRhexisEggCell:makeFlyEffect()
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setPositionType(1)
	local x,y = self:getPosition()
	
	if self.m_parent_view then 
		self.m_parent_view:addChild(particle2)
		local pos = self.m_parent_view:convertToNodeSpace(cc.p(x, y))
		particle2:setPosition(pos)
		local size = cc.Director:getInstance():getIFWinSize()
		local delay = cc.DelayTime:create(0.4)
		local move_action = cc.MoveTo:create(0.8, cc.p(size.width/2,size.height - 170));
		local function callback2() 	
			particle2:removeFromParent()
  		end
    	call2 = cc.CallFunc:create(callback2)
    	local sequence = cc.Sequence:create( delay,move_action,call2)
    	particle2:runAction(sequence)
	end
end

function EggRhexisEggCell:spineEventHandler(event)
	dump(event ,"EggRhexisView:spineEventHandler")
	if event ~= nil and event.type == "event" then
		local ani_name = event.animation
		MyPrint("spineEventHandler called，=" ,ani_name)
		if ani_name == "hammer2_" and event.eventData.name == "hit" then 
			
			for i = 1, 3, 1 do
				local str = string.format("zadantx_0", particle_index )
				local particle = ParticleController:call("createParticle", str)
				self.m_icon:addChild(particle,65536)
				local size = self.m_icon:getContentSize()
				particle:setPosition(cc.p(size.width/2 + 30 ,size.height/2 + 50))
				particle:setRotation(90)
			end
			self:setIconBroken()
			self:playReward()
			self:makeFlyEffect()
		end
	end
end

function EggRhexisEggCell:playSmashing(delay_time)
	self:addHammerEffect(delay_time)
	self.m_isBusy  = true
end

function EggRhexisEggCell:playSmashingClear()
	self:setIconBroken()
end

return EggRhexisEggCell
