local HongBaoItemGetView = class("HongBaoItemGetView", function()
 return PopupBaseView:create() 
end)



function HongBaoItemGetView:ctor()
	
	Drequire("game.FestivalActivities.HongBaoItemGetView_ui"):create(self, 5)
	
	
    self.controller =  require("game.FestivalActivities.FestivalActRedPacketCtr").getInstance()
 
	
end

function HongBaoItemGetView:create() 	

	local node = HongBaoItemGetView.new(data,ccb_ui)
	if node:initNode() then return node end
end

function HongBaoItemGetView:initNode( )	

 self:refreshUI()
   
   
      
	return true
end




function HongBaoItemGetView:refreshUI()	
    dump(self.controller.getRedPacketRecord,"HongBaoItemGetView:refreshUI--------",10)
    self.ui.m_headIconNode:removeAllChildren()
    local sf = CCLoadSprite:call("getSF", self.controller.getRedPacketRecord.playerPic..".png")
    local pic = "g044.png"
    if sf then
         pic = self.controller.getRedPacketRecord.playerPic..".png"  

    end
    local image = CCLoadSprite:call("createSprite",pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", image, 84, true)
    self.ui.m_headIconNode:addChild(image)


    local headImgNode = HFHeadImgNode:call("create")
    if CCCommonUtilsForLua:call("isUseCustomPic", self.controller.getRedPacketRecord.playerPicver) then
        if headImgNode then
            headImgNode:call("initHeadImgUrl2", self.ui.m_headIconNode, CCCommonUtilsForLua:call("getCustomPicUrl", self.controller.getRedPacketRecord.sendUid, self.controller.getRedPacketRecord.playerPicver), 1.0, 84, true)
        end
    end
    
    if self.controller.getRedPacketRecord.state == 1 or self.controller.getRedPacketRecord.state == 3 then
       self.ui.m_goldGetNode:setVisible(true)

        self.ui.m_nameTxt:setString(self.controller.getRedPacketRecord.playerName )
        self.ui.m_goldGetTxt:setString(self.controller.getRedPacketRecord.getCount)    

        self.ui.m_nodeItem:removeAllChildren()
    
        LibaoCommonFunc.createItemInfoShow(self.controller.getRedPacketRecord.item, self.ui.m_nodeItem, 78, nil, nil, nil, true)

          self.ui.m_lbStateDesc:setVisible(false)
    else
        self.ui.m_goldGetNode:setVisible(false)  

        self.ui.m_lbStateDesc:setVisible(true)  

        local desc = {"650484","650485","650486","650487","650488","650489"}
       if self.controller.getRedPacketRecord.state >= 0 and self.controller.getRedPacketRecord.state < 5 then

          self.ui.m_lbStateDesc:setString(getLang(desc[self.controller.getRedPacketRecord.state+1]))
       end
       

    end
    local itemName =  getLang(CCCommonUtilsForLua:call("getPropById", self.controller.getRedPacketRecord.item.itemId, "name")) or ""
   
    self.ui.m_getInfoTxt:setString(getLang("650490",self.controller.getRedPacketRecord.redPacketGet,self.controller.getRedPacketRecord.redPacketMax,self.controller.getRedPacketRecord.itemGet,self.controller.getRedPacketRecord.itemMax,itemName))
     self.ui:setTableViewDataSource("m_tableview",  self.controller.getRedPacketRecord.record)
     self.ui.m_bottomMsg:setString(getLang("650491",self.controller.getRedPacketRecord.redPacketEffectTime))
end

function HongBaoItemGetView:onEnter()
	--self:setTitleName(getLang("170201")) 
   --registerScriptObserver(self, self.refreshUI, "HongBaoItemGetView_refresh")
  
   
end

function HongBaoItemGetView:onExit()	
   -- unregisterScriptObserver(self, "HongBaoItemGetView_refresh")
   
   
end

function HongBaoItemGetView:onBackBtnClick( ... )
  -- body
   PopupViewController:call("removePopupView", self)

end



return HongBaoItemGetView
