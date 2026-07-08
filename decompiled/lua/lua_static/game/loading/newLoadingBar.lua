--lua进度条
local newLoadingBar = class("newLoadingBar", cc.Node)

function newLoadingBar:create(loadingId)
    local layer = newLoadingBar.new()
    Drequire("game.loading.newLoadingBar_ui"):create(layer, 0,nil)
    if layer:initNode(loadingId) then
        return layer
    end
   
end

function newLoadingBar:initNode(loadingId)
    tolua.cast(self.ui.m_clipPro, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_clipProAR, "cc.ClippingRectangleNode")
    local loadingBarRes = string.format("loading_bar%d.png", loadingId)
    local loadingProRes = string.format("loading_progress%d.png", loadingId)
    local loadingKuangRes = string.format("loading_bar_BG%d.png", loadingId)
    local loadingBar = CCLoadSprite:createSprite(loadingBarRes)
    local loadingBarSize = loadingBar:getContentSize()
   
    local bgSF = CCLoadSprite:call("getSF", loadingBarRes)
    if bgSF then
        self.ui.m_sprDi:setSpriteFrame(bgSF)
    end
  
    local bgSF = CCLoadSprite:call("getSF", loadingBarRes)
    if bgSF then
        self.ui.m_sprDi:setSpriteFrame(bgSF)
    end
    local proSF = CCLoadSprite:call("getSF", loadingProRes)
    if proSF then
        self.ui.m_sprPro:setSpriteFrame(proSF)
    end
    local proARSF = CCLoadSprite:call("getSF", loadingBarRes)
    if proARSF then
        self.ui.m_sprProAR:setSpriteFrame(proARSF)
    end
    local kaungSF = CCLoadSprite:call("getSF", loadingKuangRes)
    if kaungSF then
        self.ui.m_sprKuang:setSpriteFrame(kaungSF)
    end

    self.loadingSize = cc.size(loadingBarSize.width,loadingBarSize.height)
   
     local rect = cc.rect(0, 0, 0, self.loadingSize.height)
     self.ui.m_clipPro:setClippingRegion(rect)  
     self.ui.m_clipProAR:setClippingRegion(rect)  
    self.ui.m_clipProAR:setVisible( self:isFlip())
    if self:isFlip() then
        local rect =  self.ui.m_clipPro:getClippingRegion()
        rect.width =  self.loadingSize.width  
        self.ui.m_clipPro:setClippingRegion(rect)  
    end
    local flipNode = self:getFlipNode()
     --加进度条头上的光效
     local parNode = CCNode:create()
     parNode:setPosition(ccp(0,self.loadingSize.height/2))
     for i=1,3 do
        local resName = string.format("Loading_%d", i)
        local particle = ParticleController:call("createParticle",resName)
        if particle then
            parNode:addChild(particle)
        end
     end
     self.parNode = parNode
     flipNode:addChild(parNode)
     
   
    return true
end
function newLoadingBar:getFlipNode()
   if not self:isFlip() then
      return  self.ui.m_clipPro
   end
   return  self.ui.m_clipProAR
end




function newLoadingBar:isFlip()
    if  CCCommonUtilsForLua:call("getLanguage") == "ar" then
        return true
    end
    return false
end

function newLoadingBar:updateLoadingBar(ref)
    if not ref then
        return
    end
    local flipNode = self:getFlipNode()
   
    local m_steps = tonumber(ref:getCString()) or 0
    local pro = m_steps/100
    
   
    local rect = flipNode:getClippingRegion()
    rect.width =  self.loadingSize.width  * pro
    flipNode:setClippingRegion(rect)  
    self.parNode:setPositionX(rect.width)
  
    
end
function newLoadingBar:onEnter()
    registerScriptObserver(self, self.updateLoadingBar, "LOADING_SCENE_UPDATE_PROGRESS")
end
function newLoadingBar:onExit()
    unregisterScriptObserver(self, "LOADING_SCENE_UPDATE_PROGRESS")
end
return newLoadingBar