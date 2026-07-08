local TreasureMapActRewardView = class("TreasureMapActRewardView", function()
    return PopupBaseView:create() 
end)

TreasureMapActRewardView.__index = TreasureMapActRewardView

--type   1:选择自己拥有的   2：选择全部的藏宝图

function TreasureMapActRewardView:ctor()
   
  
  Drequire("game.FestivalActivities.TreasureMap.TreasureMapActRewardView_ui"):create(self, 0)
   self.controller = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()
  

     self.fillterData = 
    {
      localStr = "TreasureMapActRewardView_fillter",
      msg = "TreasureMapActRewardView_fillter_refresh",
      okFunc = function ( )
        self.selectView = nil
        self:refreshUI()
      end
   }
end

function TreasureMapActRewardView:create()
	local node = TreasureMapActRewardView.new()
	if node:initNode() then return node end
end

function TreasureMapActRewardView:initNode( )	
  self.ui.m_labelTitle:setString(getLang("670089"))
  self.controller.cellType = 4
  self.controller.curSelectItemId = 0
  self:refreshUI()

	return true
end

function TreasureMapActRewardView:refreshUI()
 
     self.ui:setTableViewDataSource("m_tbTreasure",  self.controller:getFillterMapIds(self.controller.mapItemIds,self.fillterData.localStr))
end




function TreasureMapActRewardView:onClickFillter()
    if not  self.selectView then
        self.selectView = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActSelectLayer"):create( self.fillterData)
        self:addChild(self.selectView)
    end
        
end


function TreasureMapActRewardView:onEnter( )
   self:setTitleName(getLang("350405"))
end

function TreasureMapActRewardView:onExit( )
  
    self.controller.curSelectItemId = 0
    self.controller.cellType = 0
end
return TreasureMapActRewardView
