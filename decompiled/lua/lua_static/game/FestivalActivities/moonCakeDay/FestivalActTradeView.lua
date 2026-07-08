local FestivalActTradeView = class("FestivalActTradeView", function()
    return PopupBaseView:create() 
end)

FestivalActTradeView.__index = FestivalActTradeView

function FestivalActTradeView:ctor()
   
    Drequire("game.FestivalActivities.moonCakeDay.FestivalActTradeView_ui"):create(self, 0)
    self.controller = require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr").getInstance()
     self.itemNum = 0
    
    self.nodeData ={}
    for i=1,2 do
        local data = {}
        data.curIndex = self:getDefaultIndex(i)
        local info = ToolController:call("getToolInfoForLua",self.controller.items[data.curIndex])   
       
        data.parentNode = self.ui["m_nodeItem"..i]
       
        data.lbNum = self.ui["m_lbItemNum"..i]
        table.insert(self.nodeData,data)
    end


     self.itemNum =  self:getMyItemDefaultValue()

end

function FestivalActTradeView:create()
	local node = FestivalActTradeView.new()
	if node:initNode() then return node end
end

function FestivalActTradeView:initNode( )	
    
   for i=1,2 do
    self:refreshUI(i)
   end
	return true
end
---type 我提供的  2 我需要的
function FestivalActTradeView:getDefaultIndex(type)
  

    local max = 0
    local index = 0
    local targetIndex = 0
    for i,v in ipairs(self.controller.items) do
        if self.controller.curDayMaterialID ~=  v then
            local info = ToolController:call("getToolInfoForLua",tonumber(v))            
            local num =  info == nil and 0 or info:call("getCNT")
            if num > max then
               index = i
               max = num
            end
            if index == 0 then
               index = i
            end
        else

            targetIndex = i
        end
          

     end

     return type == 1 and index or targetIndex



end
function FestivalActTradeView:refreshUI(tag)

    if tag < 1 or tag >2 then  return end

     local data = self.nodeData[tag]
     data.parentNode:removeAllChildren()
     local item = {}
     item.type = 0
     item.itemId = self.controller.items[data.curIndex]
     LibaoCommonFunc.createItemInfoShow(item, data.parentNode, 84, nil, nil, nil, true)

   
   if tag == 1 then
      self:refreshItemNum(self.itemNum)
   end
    

      Dprint("FestivalActTradeView--refreshUI----",self.itemNum,item.itemId)
   

end
function FestivalActTradeView:refreshItemNum( num )
        
   self.ui.m_lbItemNum1:setString( self.itemNum)
    self.ui.m_lbItemNum2:setString( self.itemNum)
end

function FestivalActTradeView:onClickStartTrade( ... )


    local fromId = self.controller.items[self.nodeData[1].curIndex]
    local toId = self.controller.items[self.nodeData[2].curIndex]

    if tonumber(fromId) == tonumber(toId) then

       CCCommonUtilsForLua:call("flyText", getLang("")) --相同材料不能交易
       return
    end

    if self.itemNum <= 0 then
       CCCommonUtilsForLua:call("flyText", getLang("102198"))
      return
    end


    Dprint("onClickStartTrade----",fromId,toId,self.itemNum)
    self.controller:reqStartTrade(fromId,toId,self.itemNum)

      self:call("closeSelf")
end
function FestivalActTradeView:onSubClick(pSender, event)   
      
   ---更新数量

    local fromid = self.controller.items[self.nodeData[1].curIndex]
    local toid = self.controller.items[self.nodeData[2].curIndex]
   self.itemNum =   math.max(self.itemNum - self.controller:getMinTradeNum(fromid,toid),0)

    self:refreshItemNum(self.itemNum)

end

function FestivalActTradeView:onAddClick(pSender, event)

    local fromid = self.controller.items[self.nodeData[1].curIndex]
    local toid = self.controller.items[self.nodeData[2].curIndex]

    local info = ToolController:call("getToolInfoForLua",tonumber(fromid))   
       
    local max = info == nil and 0 or info:call("getCNT")


    local  minTradeNum = self.controller:getMinTradeNum(fromid,toid)

    if  self.itemNum + minTradeNum  > max then
        tradeNum = self.itemNum
    else
      tradeNum = self.itemNum + minTradeNum 
    end

    self.itemNum =  tradeNum

    self:refreshItemNum(tradeNum)

end

function FestivalActTradeView:onClickBtnLeft(pSender, event)

    local tag = tolua.cast(pSender,"cc.Node"):getTag()
     if tag < 1 or tag >2 then  return end

     --更新index
       
    
       self:getNextItemIndex(1,tag)
       

    
    

     if tag == 1 then
         self.itemNum =  self:getMyItemDefaultValue()
      
     end

    self:refreshUI(tag)


end


function FestivalActTradeView:onClickBtnRight(pSender, event)
      local tag = tolua.cast(pSender,"cc.Node"):getTag()
     if tag < 1 or tag >2 then  return end
        --更新index
      self:getNextItemIndex(2,tag)
    

      if tag == 1 then

         self.itemNum =self:getMyItemDefaultValue()
     
     end
       self:refreshUI(tag)
end


---帅选下一个循环展示的 物品   type1,左边按钮 2 右边按钮  ，tag 1 左边我的物品  2 右边要交换的物品
function  FestivalActTradeView:getNextItemIndex( type ,tag)

    
    if type == 1 then


       if self.nodeData[tag].curIndex == 1 then
          self.nodeData[tag].curIndex = #self.controller.items
       else
           self.nodeData[tag].curIndex =  (self.nodeData[tag].curIndex - 1 )% (#self.controller.items +1)
       end
       
    else
        if self.nodeData[tag].curIndex  == #self.controller.items then
            
            self.nodeData[tag].curIndex = 1
        else
            self.nodeData[tag].curIndex =  (self.nodeData[tag].curIndex +1 )% (#self.controller.items +1)
        end


    end



    local otherIndex = tag == 1 and self.nodeData[2].curIndex  or  self.nodeData[1].curIndex

    if otherIndex == self.nodeData[tag].curIndex then
       self:getNextItemIndex(type,tag)
    end

    Dprint("getNextItemIndex----self.nodeData[2].curIndex---self.nodeData[1].curIndex",self.nodeData[1].curIndex,self.nodeData[2].curIndex)

end

--获得我拥有的 物品 的  兑换默认值
function FestivalActTradeView:getMyItemDefaultValue( )


   local itemID =  self.controller.items[self.nodeData[1].curIndex]

   local info = ToolController:call("getToolInfoForLua",tonumber(itemID))  

    local fromid = self.controller.items[self.nodeData[1].curIndex]
    local toid = self.controller.items[self.nodeData[2].curIndex] 
    local minTradeNum = self.controller:getMinTradeNum(fromid,toid)
    Dprint("minTradeNum------",minTradeNum,fromid,toid)
    local  itemNum = info == nil and 0 or info:call("getCNT")
   return itemNum > 0 and (itemNum - itemNum %  minTradeNum) or 0
 
  -- body
end



function FestivalActTradeView:onCloseButtonClick( ... )
      self:call("closeSelf")
end



function FestivalActTradeView:onEnter( )
   -- registerScriptObserver(self, self.refreshUI, "FestivalActTradeView_refresh")
   
  
end

function FestivalActTradeView:onExit( )
   -- unregisterScriptObserver(self, "FestivalActTradeView_refresh")
  
end


return FestivalActTradeView