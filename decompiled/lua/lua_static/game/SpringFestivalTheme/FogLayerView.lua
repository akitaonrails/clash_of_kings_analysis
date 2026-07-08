 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local  SpringFestivalThemeCtl = require("game.SpringFestivalTheme.SpringFestivalThemeCtl").getInstance()

local FogLayerView = class("FogLayerView", function( )
   return PopupBaseView:create()
end)

function FogLayerView:create()

	CCLoadSprite:call("loadDynamicResourceByName", "PveFog_face")
	CCLoadSprite:call("loadDynamicResourceByName", "pve_map_1")

	local view = FogLayerView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FogLayerView.ccbi",0,nil,true,nil)
	if view:initNode() then return view end
end

function  FogLayerView:ctor()

end

function FogLayerView:getSpine(spineName)

	local atlas = "sk_"..spineName..".atlas"
	local josn = spineName..".json"
   --'animation' 
  return   self:createAnimation(atlas,josn)
end 

function FogLayerView:createAnimation( fileName,jsonName)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

function FogLayerView:initNode( ) 

	return true
	
end



function FogLayerView:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	 end
  end
  self.ui.m_layerPageIcon:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self.ui.m_layerPageIcon:registerScriptTouchHandler(touchHandle)
  self.ui.m_layerPageIcon:setTouchEnabled(true)
  self.ui.m_layerPageIcon:setSwallowsTouches(true)
end
function FogLayerView:onTouchBegan( x,y )


end




function FogLayerView:refreshUI()
   self.configs = SpringFestivalThemeCtl:getMainConfig()

   for k,v in pairs(self.configs) do  
     
	 local node =   SpringFestivalThemeMainIcon:create(v)

	  if self.ui["m_pNode"..v.nodeId] then 
        self.ui["m_pNode"..v.nodeId]:removeAllChildren()
		self.ui["m_pNode"..v.nodeId]:addChild(node)
	  end 
   end 

end

function FogLayerView:updateRedEnvelopes(tbl)

    
	local  isEnabled = (tbl.hasSign ~= nil) and  (tbl.hasSign == "0") --未打卡

	self.ui.m_pRedEnvelopes:setEnabled(isEnabled) --需要一个不可点击的图片
    self.ui.m_pNodeTx:setVisible(isEnabled)
	self.ui.m_pRedEnvelopes:setVisible(isEnabled)
end

function FogLayerView:onRedEnvelopes()
   
	self.ui.m_pRedEnvelopes:setEnabled(false)
	SpringFestivalThemeCtl:requestThemenReward()
 
end

function FogLayerView:onEnter( )

	-- require("game.activity.NewYearGiftbag.NewYearGiftbagMgr").getInstance():firstPopupView()
	-- gNotifierCenter:listen("msg_updateRedEnvelopes", self.updateRedEnvelopes, self) -- 矿点解锁动画 
    -- self:setTitleName(getLang("52512590"))
end


function FogLayerView:onExit( )
 --刷新总入口icon小红点

--	gNotifierCenter:ignore("msg_updateRedEnvelopes", self.updateRedEnvelopes, self)
	
end

function FogLayerView:onCleanup()

 
end


function FogLayerView:addButtonPartivle(node)
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			--particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			node:addChild(particle)
		end
	end
end 



return FogLayerView
