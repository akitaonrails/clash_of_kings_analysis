local TreasureMapActStartTradeView = class("TreasureMapActStartTradeView", function()
    return PopupBaseView:create() 
end)

TreasureMapActStartTradeView.__index = TreasureMapActStartTradeView
--- type   1  藏宝图交换    2 金币交易
function TreasureMapActStartTradeView:ctor(mapType)
   
    Drequire("game.FestivalActivities.TreasureMap.TreasureMapActStartTradeView_ui"):create(self, 0)
    self.controller = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()
    self.type = mapType


    self.coin = 0
    self.fromId = ""
    self.toId = ""

end

function TreasureMapActStartTradeView:create(mapType)
	local node = TreasureMapActStartTradeView.new(mapType)
	if node:initNode() then return node end
end

function TreasureMapActStartTradeView:initNode( )	
    
  self.ui.m_nodeMyNeed:setVisible(self.type == 1)
  self.ui.m_nodeCoin:setVisible(self.type == 2)
  self.ui.m_lbTitle:setString(self.type == 1 and getLang("670069")  or getLang("670070"))


   self:refreshUI(self.type)

	return true
end



function TreasureMapActStartTradeView:refreshUI(mapType)

   local data = {
    {
      itemid = self.fromId,
      parentNode = self.ui.m_nodeItem1

    },

    {
      itemid = mapType == 1 and self.toId or 5,
      parentNode = mapType == 1 and self.ui.m_nodeItem2 or self.ui.m_nodeItemCoin

    },
      
   }
    for i=1,#data do
          self.ui["m_itembg"..i]:setVisible(data[i].itemid == "")
          if data[i].itemid ~=  "" then
              data[i].parentNode:removeAllChildren()
              local item = {}
              item.type = 0
              item.itemId = data[i].itemid
         
              LibaoCommonFunc.createItemInfoShow(item,  data[i].parentNode, 94, nil, nil, nil, true)
              
          end
         
         
    end

      self.ui.m_lbItemNum:setString( self.coin)

end




function TreasureMapActStartTradeView:onClickStartTrade( ... )

    if self.fromId == "" or (self.toId == "" and self.type == 1)then return end
    local toId = self.type == 2 and "gold" or self.toId
    

   -- Dprint("onClickStartTrade----",self.fromId,self.toId)
    local coin =  self.type == 1 and nil or self.coin
    self.controller:reqStartTrade(self.fromId,toId,1,coin)

      self:call("closeSelf")
end
function TreasureMapActStartTradeView:onSubClick(pSender, event)   
      
   ---更新数量ok
    if self.fromId == "" or self.controller.tradeSell[self.fromId] == nil then
      return
    end
    self.coin = self.coin - 1
    self.coin = math.max(self.controller.tradeSell[self.fromId].minNum,self.coin)
    self.ui.m_lbItemNum:setString( self.coin)

end

function TreasureMapActStartTradeView:onAddClick(pSender, event)
    if self.fromId == "" or self.controller.tradeSell[self.fromId] == nil then
      return
    end

    self.coin = self.coin + 1
    self.coin = math.min(self.controller.tradeSell[self.fromId].maxNum,self.coin)
    self.ui.m_lbItemNum:setString( self.coin)
end




function TreasureMapActStartTradeView:onCloseButtonClick( ... )
      self:call("closeSelf")
end



function TreasureMapActStartTradeView:onClickSelect(  pSender, event )
     local tag = tolua.cast(pSender,"cc.Node"):getTag()
     if tag < 1 and tag > 2  then return end
      --dump(tag,"onClickSelect----tag---")
      
     local view = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActSelectTradeItem"):create(tag,function ( itemid )
     -- dump(itemid,"onClickSelect----itemid----")
          if tag ==  1  then
              self.fromId = itemid
          else
              self.toId = itemid              
          end

          if itemid == "" or itemid == 0 then
              return
          end

          --判断选择的物品是否是同品质
         -- Dprint("getIsTheSameQuality-----",self.fromId,self.toId,self.controller:getIsTheSameQuality(self.fromId,self.toId ) )
         self.controller.forceFillter = {quality = self.controller.allMapData[itemid].quality} 
         
          if self.type == 1 and self.fromId ~= "" and self.toId~= "" then
                 if  self.fromId  == self.toId then
                     CCCommonUtilsForLua:call("flyHint", "", "", getLang("670486"),4,0,true)
                     return
                 end

                 if self.controller:getIsTheSameQuality(self.fromId,self.toId ) == false then
                     CCCommonUtilsForLua:call("flyHint", "", "", getLang("670080"),4,0,true)
                     return
                 end               

             
          end
          if self.type == 2 then

            ---更新价格
              self.coin = self.controller.tradeSell[self.fromId].minNum
          end
          
          self:refreshUI(self.type)        

     end)


      PopupViewController:addPopupView(view)
      
end



function TreasureMapActStartTradeView:onEnter( )
   -- registerScriptObserver(self, self.refreshUI, "TreasureMapActStartTradeView_refresh")
   self.controller.forceFillter = {}
  
end

function TreasureMapActStartTradeView:onExit( )
   -- unregisterScriptObserver(self, "TreasureMapActStartTradeView_refresh")
   self.controller.forceFillter = {}
end


return TreasureMapActStartTradeView