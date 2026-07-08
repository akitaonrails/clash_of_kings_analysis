-- 新海域捐献Cell
local SeaWarDonateCell = class("SeaWarDonateCell", function()
    return CCTableViewCell:new() 
end)

function SeaWarDonateCell:create()
    local view = SeaWarDonateCell.new()
     view.ctrl = require("game.seaWar.donate.SeaWarDonateController").getInstance()
     Drequire("game.troopsTranningRank.TroopsTranningDonateCell_ui"):create(view, 0)
     view:registerTouch()
    return view
end

function SeaWarDonateCell:refreshCell( ids, idx )
  local donateItems = self.ctrl.donateItems
   self.ids = ids
   self.itemNum = {}
   for i=1,5 do
     local itemId = self.ids[i]
       self.ui["m_itemNode"..i]:setVisible(itemId ~= nil)
       if itemId then
          local iconNode = self.ui["m_iconNode"..i]
          iconNode:removeAllChildren()
          local count = getToolCount(itemId)
          for k, v in ipairs(donateItems) do
            if v.itemId == itemId then
              count = count - atoi(v.num)
              break
            end
          end
          local data = {type = 0,itemId = itemId,num = count}
          LibaoCommonFunc.createItemInfoShow(data,  iconNode, 76, nil, nil, nil, true, nil, nil, {notShowBoxDetail=true})

          self.itemNum[itemId] = data.num
          self:updateNum(itemId)
        end
   end
end

function SeaWarDonateCell:updateNum(itemId)
  local num = self.itemNum[itemId]
  for i=1,5 do
    if itemId == self.ids[i] then
      self.ui["m_numLabel"..i]:setString(num)
      if num == 0 then
         self:setGray(self.ui["m_iconNode"..i])
      end
    end
  end
end

function SeaWarDonateCell:registerTouch( ... )
  -- body
     local function touchHandle(eventType, x, y)
      if eventType == "began" then
        return self:onTouchBegan(x, y)
      elseif eventType == "ended" then
        self:onTouchEnded(x, y)
      end
   end
  
   self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
   self.ui.m_touchLayer:setTouchEnabled(true)
   self.ui.m_touchLayer:setSwallowsTouches(false)

end

function SeaWarDonateCell:onTouchBegan( x,y )
  self.touchPoint = cc.p(x, y)
  for i,v in ipairs( self.ids) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) then
        return true
    end
  end
  
  return false
end

function SeaWarDonateCell:onTouchEnded( x,y ) 
  if self.touchPoint and ccpDistance(self.touchPoint, cc.p(x, y)) > 10 then 
    return 
  end
 
  for i,v in ipairs( self.ids) do
      -- local count = getToolCount(v) 
      local count = self.itemNum[v]
      if  touchInside(self.ui["m_sprBg"..i], x, y) and count > 0  then
           if count == 1 then
              self.itemNum[v] = 0
              self:updateNum(v)
              local dict = CCDictionary:create()
              dict:setObject(CCString:create(v), "itemId")
              dict:setObject(CCInteger:create(1), "num")
              CCSafeNotificationCenter:postNotification( "SeaWarDonate_select",dict)
           else
              self:popUseItemSelect(v)
           end
            
           break
        end
  end
end
function SeaWarDonateCell:popUseItemSelect( itemId)
  --  local count = getToolCount(itemId) 
  local count = self.itemNum[itemId]
   local itemName = getLang(CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "name"))
   local  data = {}
    data.itemId = itemId
    data.minNum = math.min(count,1)
    data.maxNum = count
    data.content = "80000220"
    data.itemName = itemName
    data.contentNum = self.ctrl.nowTabItemConfig[itemId] / self.ctrl.nowTabBaseNum
    data.btn1Name = getLang("350241")
    data.btn2Name = getLang("115801")

    data.okCallBack = function (num)
          self.itemNum[itemId] = self.itemNum[itemId] - num
          self:updateNum(itemId)
          local curView = PopupViewController:call("getCurrentPopupView")  
            PopupViewController:call("removePopupView", curView)
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(itemId), "itemId")
            dict:setObject(CCInteger:create(num), "num")
            CCSafeNotificationCenter:postNotification( "SeaWarDonate_select",dict)
        end

    data.cancelCallBack = function ( ... )		
        local curView = PopupViewController:call("getCurrentPopupView")  
          PopupViewController:call("removePopupView", curView)
        end

    local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data)
    PopupViewController:addPopupView(view)     
  
end

function SeaWarDonateCell:setGray( node )
    -- body
      local spritebg =node:getChildByTag(GOODS_BG_TAG)
      local spriteicon =node:getChildByTag(GOODS_ICON_TAG)
      if spritebg then
         CCCommonUtilsForLua:call("setSpriteGray", spritebg, true)
      end

      if spriteicon then
          CCCommonUtilsForLua:call("setSpriteGray", spriteicon, true)
      end
end

return SeaWarDonateCell