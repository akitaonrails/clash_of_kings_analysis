local FestivalActCoinFountainlaohuji = class("FestivalActCoinFountainlaohuji", function( )
	  return PopupBaseView:create()
end)

function FestivalActCoinFountainlaohuji:ctor(data, ccb_ui)

    self.data = data
	self.COUNT = 6
	self.controller = require("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainCtr").getInstance()
end

function FestivalActCoinFountainlaohuji:create(data, ccb_ui)
	local view = FestivalActCoinFountainlaohuji.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainlaohuji_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActCoinFountainlaohuji:initNode( )


   --registerTouchHandler(self)
     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101274"))     
    
	 self.ui.m_getButton:setVisible(false)
	 
	 local jsonName = "fiveYearLaohuji.json"
	 local atlasName = "sk_fiveYearLaohuji.atlas"

	 if self.controller.picType > 0 then
		jsonName = "fiveYearLaohuji_" .. self.controller.picType .. ".json"
		atlasName = "sk_fiveYearLaohuji_" .. self.controller.picType .. ".atlas"
	 end

      --播放动画
     local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

	local json = rootPath .. jsonName
	local atlas = rootPath .. atlasName
		--Dprint("animationObj---000-",json,atlas)

	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		  self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		--Dprint("animationObj----",json,atlas)
		if self.animationObj then   

			self.animationObj:setAnimation(0, "start", false)
			self.ui.m_nodeSpine:addChild(self.animationObj)
             local function animationCallBack( event )
             	 dump(event,"event------")
             	 if  event ~= nil and  event.animation == "start" then
             	 	 if event.type == "complete" then
                         self.animationObj:setAnimation(0, "loop", true)
                         self.ui.m_getButton:setVisible(true)
                         
             	 	 elseif event.type == "event" then
					             	 	 	---创建 x 号
					     local label = cc.LabelBMFont:create('x', "pve_fnt_title.fnt")
					      label:setColor(cc.c3b(0,0,0))
					      label:setScale(1.5)
					      self.ui.m_nodex:addChild(label)
             	 	 	 for i=1,#self.data do
                           self:createLaohujiItem(i)
                          end

             	 	 end
             	 	
             	 	
            		
            	end   
             end 
			 self.animationObj:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
			self.animationObj:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_EVENT)
		end
	end    
	
	return true
end

function  FestivalActCoinFountainlaohuji:addParticle()
	-- 1:文明结晶粒子
	local particleConfig = {
		["1"] = {{"caihua_bao.plist", cc.p(273,400), 1},
				{"caihua_luo.plist", cc.p(273, 400), 1}, 
				{"wenmingjiejing_dian.plist", cc.p(80, 150), 1}, 
				{"wenmingjiejing_xx.plist", cc.p(411, 150), 1}}
				
	}
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
	local config = particleConfig[tostring(self.controller.picType)] or particleConfig["1"]
	if config then
		dump(config, "particleConfigparticleConfig", 10)
		for k, v in pairs(config) do
			local particelFile = ParticleController:call("createParticleForLua", rootPath .. v[1])
			particelFile:setPosition(v[2])
			particelFile:setScale(v[3])
			self.ui.m_nodeUI:addChild(particelFile)
		end
	end
end


function  FestivalActCoinFountainlaohuji:createLaohujiItem(index)

       if index < 0 or index > self.COUNT then
       	  return
       end
       local num = tostring(self.data[index])

       local parentNode = self.ui["m_clipNode"..index]
       local size = parentNode:getContentSize()
	  local clipNode  = CCClipNode:call("create", size.width, size.height)
       clipNode = tolua.cast(clipNode, "cc.Node")
       clipNode:setAnchorPoint(cc.p(0, 0))
       --clipNode:setContentSize(CCSize(self.clipNode:getContentSize().width, 0))
       parentNode:addChild(clipNode)
      local labelList = {}
	  local numLabel1 = cc.LabelBMFont:create(num, "pve_fnt_title.fnt")
	   numLabel1:setScale(1.5)
	   numLabel1:setAnchorPoint(cc.p(0.5, 0.5))
	   numLabel1:setPosition(cc.p(size.width/2,size.height*1.5))
	   numLabel1:setColor(cc.c3b(0,0,0))

	   clipNode:addChild(numLabel1) 
      if index == 6 then
		  self.ui.m_getButton:setVisible(true)
		  self:addParticle()
      end


	   local  function doAction( ... )

	   	      local interval = 0.1
	   	      local delay = cc.DelayTime:create(interval*(index-1))
	   	      dump(interval*(index-1),"delay--------")
	   	      local action = cc.MoveTo:create(interval, cc.p(numLabel1:getPositionX(),size.height/2))
	   	      -- local callfunc = cc.CallFunc:create(function ( ... )
	   	      -- 	if self.animationObj then
	   	      -- 		 self.animationObj:setAnimation(0, "loop", true)
	   	      -- 	end
	   	      	   
	   	      -- end)
	   	      local sequence = cc.Sequence:create(delay,action)

	   	      numLabel1:runAction(sequence)   	     
 	   end
 	   doAction()
       
end

function FestivalActCoinFountainlaohuji:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActCoinFountainlaohuji:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActCoinFountainlaohuji:onClickOKBtn( ... )
	      PopupViewController:call("removePopupView", self)
end 

function FestivalActCoinFountainlaohuji:onEnter( )
   
end



function FestivalActCoinFountainlaohuji:onExit( )
   
end




return FestivalActCoinFountainlaohuji