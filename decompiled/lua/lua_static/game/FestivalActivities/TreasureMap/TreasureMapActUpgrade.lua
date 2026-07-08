local TreasureMapActUpgrade = class("TreasureMapActUpgrade", function()
    return PopupBaseView:create() 
end)

TreasureMapActUpgrade.__index = TreasureMapActUpgrade

TreasureMapActUpgradeOwner = TreasureMapActUpgradeOwner or {}
ccb["TreasureMapActUpgradeOwner"] = TreasureMapActUpgradeOwner 

function TreasureMapActUpgrade:ctor(itemId)
   
    
    Drequire("game.FestivalActivities.TreasureMap.TreasureMapActUpgrade_ui"):create(self, 0)
   self.controller = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()
   self.curSelectIndex = 0
  self.item =  self.controller.allMapData[itemId]
 
end

function TreasureMapActUpgrade:create(itemId)
	local node = TreasureMapActUpgrade.new(itemId)
	if node:initNode() then return node end
end

function TreasureMapActUpgrade:initNode( )	
  --self.ui.m_titleTxt:setString(getLang("670016"))
  
    self.ui.m_upgradeBtn:setEnabled(false)
    

    self.data = self.controller:getMapItemsByType( self.item.mapType)
    --dump( self.data,"data--------")
    for i=1,#self.data do

          self:createItem( self.ui["m_sprNode"..i], self.data[i],85,85)
       
         
    
          self.ui["m_selectSpr"..i]:setVisible(false)
          if tonumber( self.data[i].itemId) == tonumber(self.item.itemId) then
             self.ui["m_selectSpr"..i]:setVisible(true)
             self.curSelectIndex = i
          end
           
    end
   -- 特效
     self.ui.m_effectNode:removeAllChildren()

      local params = {}
      
      params.tblParticles ={"UIGlow_LR_1.plist","UIGlow_LR_2.plist","UIGlow_LR_3.plist","UIGlow_LR_1.plist","UIGlow_LR_2.plist","UIGlow_LR_3.plist",
      "UIGlow_UD_1.plist","UIGlow_UD_2.plist","UIGlow_UD_3.plist", "UIGlow_UD_1.plist","UIGlow_UD_2.plist","UIGlow_UD_3.plist"}
      params.tblPositions = {cc.p(0, 149),cc.p(0, 149),cc.p(0, 149),cc.p(0, -144),cc.p(0, -144),cc.p(0, -144),
      cc.p(146, 5),cc.p(146, 5),cc.p(146, 5),cc.p(-146, 5),cc.p(-146, 5),cc.p(-146, 5)}
   
      for i,v in ipairs(params.tblParticles) do
        
          local particles =  ParticleController:call("createParticleForLua", "particle/"..v)
          self.ui.m_effectNode:addChild(particles)
          particles:setPosition( params.tblPositions[i])
      end
     

     self:refreshUI()
   
    self.animationManager = ccb["TreasureMapActUpgradeOwner"]["mAnimationManager"]

  
   
	return true
end

function TreasureMapActUpgrade:refreshUI( )
   
     ---刷新保湿的数目
    local selectItem = self.data[self.curSelectIndex]
   
     for i=1,#self.data do
        self.ui["m_num"..i]:setString( self.data[i].num)
        self.ui["m_selectSpr"..i]:setVisible(tonumber(self.data[i].itemId) == tonumber(selectItem.itemId))

     end

  

    
     

      self.ui.m_upgradeBtn:setEnabled(selectItem.num >= 4)
        
      for i=1,4 do
         self.ui["m_nodeUp"..i]:removeAllChildren()
          if i <= selectItem.num then
             
              self:createItem(self.ui["m_nodeUp"..i],selectItem,90,90)
              self.ui["m_mateName"..i]:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "goods",selectItem.itemId, "name") ))

          else
                self.ui["m_mateName"..i]:setString("")
          end

         
      end
    local upItem =self.data[ self.curSelectIndex + 1] 
    self:createItem(self.ui.m_nodeUPTarget,upItem,110,160,true)
    

  
end


function TreasureMapActUpgrade:createItem(parentNode,item,itemsize,bgsize,isCicle)
   if parentNode == nil or item == nil then return end

    parentNode:removeAllChildren()
    local bgPic = CCCommonUtilsForLua:call("getToolBgByColor", item.quality)

     if isCicle and isCicle == true then
        bgPic = "color_c_"..(item.quality)..".png"
     end
    local bg = CCLoadSprite:call("createSprite", bgPic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    CCCommonUtilsForLua:setSpriteMaxSize(bg, bgsize, true)
    parentNode:addChild(bg)
   

    local iconPic = CCCommonUtilsForLua:call("getIcon", item.itemId)
    local icon = CCLoadSprite:call("createSprite", iconPic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, itemsize, true)
    parentNode:addChild(icon)
   

end
function TreasureMapActUpgrade:playUpgradeEffect( ... )
  -- body
    self.ui.m_nodeUPTarget:stopAllActions()
    self.ui.m_effectNode:setVisible(false)
     self.animationManager:runAnimationsForSequenceNamed("Create")
     local scale = cc.ScaleTo:create(0.2,1.5)
     local scaleBack = cc.ScaleTo:create(0.1,1)
     local sequence = cc.Sequence:create(scale,scaleBack)
     self.ui.m_nodeUPTarget:runAction(sequence)
       runTimeDelayFunc(self, function()
                     self.ui.m_effectNode:setVisible(true)

            end, 0.5)

end


function TreasureMapActUpgrade:onClickItem(  pSender, event )
     local tag = tolua.cast(pSender,"cc.Node"):getTag()
     if tag < 1 and tag > 6  then return end

     if tag == 6 then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("111662"))
        return
     end
     if self.curSelectIndex ~= tag then
      
       self.curSelectIndex = tag
        self:refreshUI()
     end
    
end


function TreasureMapActUpgrade:onClickUpgradeBtn( ... )
   
  local selectItem = self.data[self.curSelectIndex]
  if not selectItem then
    return
  end

  local maxNum = math.floor(selectItem.num/4)
  local upgradeItemId = self.data[self.curSelectIndex+1].itemId
  if maxNum < 2 then
     self.controller:reqCompose( upgradeItemId,1,selectItem.itemId)
     self.ui.m_upgradeBtn:setEnabled(fasle)
     return
  end

  local  data = {}
  data.itemId = upgradeItemId
  data.minNum = math.min(selectItem.num,1)
  data.maxNum = maxNum
  data.content = "670572"
  
  data.isSupportMaxBtn = true
  data.btn1Name = getLang("138510")
  data.btn2Name = getLang("101274")
  
  data.okCallBack = function (num)
       local curView = PopupViewController:call("getCurrentPopupView")  
         PopupViewController:call("removePopupView", curView)      
       
        
        self.controller:reqCompose( data.itemId,num,selectItem.itemId)
       
  end



  local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data)
  PopupViewController:addPopupView(view)     

    
end

function TreasureMapActUpgrade:onEnter( )
  self:setTitleName(getLang("670092"))

   registerScriptObserver(self, self.refreshUI, "TreasureMapActUpgrade_refresh")
   
   registerScriptObserver(self, self.playUpgradeEffect, "TreasureMapActUpgrade_playAnimation")
end

function TreasureMapActUpgrade:onExit( )
    unregisterScriptObserver(self, "TreasureMapActUpgrade_refresh")
     unregisterScriptObserver(self, "TreasureMapActUpgrade_playAnimation")
  
end



return TreasureMapActUpgrade