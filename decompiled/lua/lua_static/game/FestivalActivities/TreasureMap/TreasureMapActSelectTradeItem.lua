local TreasureMapActSelectTradeItem = class("TreasureMapActSelectTradeItem", function()
    return PopupBaseView:create() 
end)

TreasureMapActSelectTradeItem.__index = TreasureMapActSelectTradeItem

--type   1:选择自己拥有的   2：选择全部的藏宝图

function TreasureMapActSelectTradeItem:ctor(type,func)
   
  
    Drequire("game.FestivalActivities.TreasureMap.TreasureMapActSelectTradeItem_ui"):create(self, 0)
   self.controller = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()
   self.type = type

   self.func = func

     self.fillterData = 
    {
      localStr = "TreasureMapActSelectTradeItem_fillter",
      msg = "TreasureMapActSelectTradeItem_fillter_refresh",
      okFunc = function ( )
        self.selectView = nil
        self:refreshUI()
      end
   }

  
end

function TreasureMapActSelectTradeItem:create(type,func)
	local node = TreasureMapActSelectTradeItem.new(type,func)
	if node:initNode() then return node end
end

function TreasureMapActSelectTradeItem:initNode( )	
  self.ui.m_labelTitle:setString(getLang("670089"))
  self.controller.curSelectItemId = 0
  self.controller.cellType =  self.type
  self:refreshUI()
    self.ui.m_btnok:setZOrder(100)
     self.ui.m_btncancel:setZOrder(100)
	return true
end

function TreasureMapActSelectTradeItem:refreshUI()
   --dump(self.type,"TreasureMapActSelectTradeItem:refreshUI---")

   if self.type == 1 then

       self.ui:setTableViewDataSource("m_tbTreasure",  self.controller:getFillterMapIds(self.controller.ownedMapIds,self.fillterData.localStr))
   elseif  self.type == 2 then
      self.ui:setTableViewDataSource("m_tbTreasure",  self.controller:getFillterMapIds(self.controller.mapItemIds,self.fillterData.localStr))
   end
   
     
    
   
end


function TreasureMapActSelectTradeItem:onClickok()
      self.controller.cellType = 0
       if  self.func then       
         self.func( self.controller.curSelectItemId)
      end
      self:call("closeSelf")

     

  
end

function TreasureMapActSelectTradeItem:onClickFillter()

    if not  self.selectView then
        self.selectView = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActSelectLayer"):create( self.fillterData)
        self:addChild(self.selectView)
    else
        self.selectView:setVisible(not self.selectView:isVisible())
    end
        
end



function  TreasureMapActSelectTradeItem:onClickCancel()
      self:call("closeSelf")
end


function TreasureMapActSelectTradeItem:onEnter( )
   self:setTitleName(getLang("670089"))
 end

function TreasureMapActSelectTradeItem:onExit( )
  
    self.controller.curSelectItemId = 0
    self.controller.cellType = 0
    if self.selectView then
       
       self.selectView = nil

    end
end



return TreasureMapActSelectTradeItem
