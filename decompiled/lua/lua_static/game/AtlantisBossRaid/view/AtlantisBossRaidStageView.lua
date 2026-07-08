--pve boss转阶段ui  

local AtlantisBossRaidStageView = class("AtlantisBossRaidStageView", cc.Layer)

function  AtlantisBossRaidStageView:ctor()
end

function AtlantisBossRaidStageView:create(param)
	local view = AtlantisBossRaidStageView.new()

	CCLoadSprite:call("loadDynamicResourceByName", "kongluoboss_face")
	CCLoadSprite:call("loadDynamicResourceByName", "pveboss_common_face")

	utils.getExtendClass( "Template_ui" ):create(view,"PveBossStage.ccbi",0,nil,true,nil)
	if view:initNode(param) then return view end
end


function AtlantisBossRaidStageView:initNode(param) 
	
         
	local image  = string.split(param.stageImage,"|")
    local text = string.split(param.stageText,"|")
    
	if image[1] then 
        self.ui.m_pNodeBoss:removeAllChildren()
	    local bossImage = CCLoadSprite:createSprite(image[1]..".png")
		self.ui.m_pNodeBoss:addChild(bossImage)
	end 
	
	if image[2] then 
		self.ui.m_pSpriteBg:setSpriteFrame(CCLoadSprite:call("loadResource",image[2]..".png"))
	end 
     
	self.ui.m_pLabelStageNum:setVisible(false)
	self.ui.m_pLabelStageDes:setVisible(false)
	if text[1] then 
		self.ui.m_pLabelStageNum:setVisible(true)
		self.ui.m_pLabelStageNum:setString(getLang(text[1]))
	end 
	
	if text[2] then 
		self.ui.m_pLabelStageDes:setVisible(true)
		self.ui.m_pLabelStageDes:setString(getLang(text[2]))
	end 
     
	self:runAction(utils.getDelayAction(4, function (  )
       self:removeFromParent()
    end))
    return true
end

function AtlantisBossRaidStageView:onEnter( )

end
function AtlantisBossRaidStageView:onExit( )

end
return AtlantisBossRaidStageView