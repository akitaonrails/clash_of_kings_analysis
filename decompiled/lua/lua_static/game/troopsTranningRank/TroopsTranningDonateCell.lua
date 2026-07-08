--钻石翻牌活动  奖励详情cell

local TroopsTranningDonateCell = class("TroopsTranningDonateCell", function()
    return CCTableViewCell:new() 
end)

function TroopsTranningDonateCell:create()
    local view = TroopsTranningDonateCell.new()
     view.ctrl = require("game.troopsTranningRank.TroopsTranningRankController").getInstance()
     Drequire("game.troopsTranningRank.TroopsTranningDonateCell_ui"):create(view, 0)
     view:registerTouch()
    return view
end
function TroopsTranningDonateCell:refreshCell( ids, idx )
   self.ids = ids
   for i=1,5 do
     local itemId = self.ids[i]
       self.ui["m_itemNode"..i]:setVisible(itemId ~= nil)
       if itemId then
          local iconNode = self.ui["m_iconNode"..i]
          iconNode:removeAllChildren()
          local data = {type = 0,itemId = itemId,num = getToolCount(itemId)}
          LibaoCommonFunc.createItemInfoShow(data,  iconNode, 76, nil, nil, nil, true)
          self.ui["m_numLabel"..i]:setString(data.num)
         
          if data.num == 0 then
             self:setGray(iconNode)
          end
        end
   end
end
function TroopsTranningDonateCell:registerTouch( ... )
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

function TroopsTranningDonateCell:onTouchBegan( x,y )
  for i,v in ipairs( self.ids) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) then
        return true
    end
  end
  
  return false
end

function TroopsTranningDonateCell:onTouchEnded( x,y ) 
 
  for i,v in ipairs( self.ids) do
      local count = getToolCount(v) 
      if  touchInside(self.ui["m_sprBg"..i], x, y) and count > 0  then
          
          
           if count == 1 then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(v), "itemId")
              dict:setObject(CCInteger:create(1), "num")
              CCSafeNotificationCenter:postNotification( "TroopsTranningDonate_select",dict)
           else
              self:popUseItemSelect(v)
           end
            
           break
        end
  end
end
function TroopsTranningDonateCell:popUseItemSelect( itemId)
   local count = getToolCount(itemId) 
   local  data = {}
    data.itemId = itemId
    data.minNum = math.min(count,1)
    data.maxNum = count
    data.content = "650262"
    data.contentNum = self.ctrl.donateItemConfig[itemId]
    data.btn1Name = getLang("350241")
    data.btn2Name = getLang("115801")

    data.okCallBack = function (num)
          local curView = PopupViewController:call("getCurrentPopupView")  
            PopupViewController:call("removePopupView", curView)
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(itemId), "itemId")
            dict:setObject(CCInteger:create(num), "num")
            CCSafeNotificationCenter:postNotification( "TroopsTranningDonate_select",dict)
        end

    data.cancelCallBack = function ( ... )		
        local curView = PopupViewController:call("getCurrentPopupView")  
          PopupViewController:call("removePopupView", curView)
        end

    local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data)
    PopupViewController:addPopupView(view)     
  
end

function TroopsTranningDonateCell:setGray( node )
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


return TroopsTranningDonateCell
