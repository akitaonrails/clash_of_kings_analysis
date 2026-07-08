-- 十一周年入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local PreferredGiftPackIcon = class("PreferredGiftPackIcon",superClass)
local PreferredGiftPackCtl = require("game.activity.PreferredGiftPack.PreferredGiftPackCtl").getInstance()

function PreferredGiftPackIcon.create(iconSize, contentSize)
    local view = PreferredGiftPackIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function PreferredGiftPackIcon:initView(iconSize, contentSize)
	self.ctl = PreferredGiftPackCtl
	self.m_iconSize = CCSize(85,85)
	self:setContentSize(iconSize)
	self:setVisible(false)
	PreferredGiftPackCtl:isCanShow()
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end


function PreferredGiftPackIcon:refreshUI()
     
	--背景注释掉
    -- local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	-- bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "PreferredGiftPack_face")
	local icon = getSafeSprite("icon_pgp_youxuan.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end


   
	local timeBg = getSafeSprite("technology_11.png")
  timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 0))
	timeBg:setScaleX(0.7)
	timeBg:setScaleY(0.9)
    self:addChild(timeBg)

	self.labelTime = cc.Marquee:createEasy("", {x=0, y=0, width=self.m_iconSize.width, height=18}, 14, 8)
    self.labelTime:setPosition(ccp((self.m_iconSize.width) * 0.5,  -10))
    self.labelTime:setAnchorPoint(ccp(0.5, 0))
    self:addChild(self.labelTime, 2)
    -- utils.attachBgToLabel(self.labelTime,"technology_11.png",-20)


    local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_MAIN and (not PreferredGiftPackCtl:loadGiftFinish()))

end

function PreferredGiftPackIcon:onSceneChanged(sceneId)
	self:setVisible(sceneId == SCENE_ID_MAIN and (not PreferredGiftPackCtl:loadGiftFinish()))
end

function PreferredGiftPackIcon:touchEvent()

	if PreferredGiftPackCtl:loadGiftFinish() then
		
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9440329"))
		return  
	end

	PreferredGiftPackCtl:showPopView()
end


function PreferredGiftPackIcon:updateTime()
  --182078=剩余时间:{0}
  if self.endTime >= 0 then
   	self.labelTime:setString(CC_SECTOA(self.endTime))
    self.endTime = self.endTime - 1
  else
    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
	  self:setVisible(false)
    end
  end
end


function PreferredGiftPackIcon:updateData()
    self:setVisible(PreferredGiftPackCtl:isCanShow() and sceneId == SCENE_ID_MAIN)
end

function PreferredGiftPackIcon:onEnter()

	 self.endTime = PreferredGiftPackCtl:getEndTime() - getTimeStamp()
	
	 if self.endTime > 0 then
	   	 if self.entry then
			unscheduleLuaScriptFunc(self.entry)
			self.entry = nil
    	end
   		 self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    end
	
	--  gNotifierCenter:listen("libao_init_Finish", self.updateData, self)
end

function PreferredGiftPackIcon:onExit()
 if self.entry then
    unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
  end
 --   gNotifierCenter:ignore("libao_init_Finish", self.updateData, self)
end

return PreferredGiftPackIcon