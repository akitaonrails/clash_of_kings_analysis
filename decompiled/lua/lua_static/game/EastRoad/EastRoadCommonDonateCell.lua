--漫游东大路通用道具捐献cell

local EastRoadCommonDonateCell = class("EastRoadCommonDonateCell", function()
    return CCTableViewCell:new() 
end)

function EastRoadCommonDonateCell:create()
    local view = EastRoadCommonDonateCell.new()
    
     Drequire("game.EastRoad.EastRoadCommonDonateCell_ui"):create(view, 0)
     view:registerTouch()
    return view
end
function EastRoadCommonDonateCell:refreshCell( ids, idx )
   self.ids = ids
   for i=1,4 do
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
function EastRoadCommonDonateCell:registerTouch( ... )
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

function EastRoadCommonDonateCell:onTouchBegan( x,y )
  for i,v in ipairs( self.ids) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) then
        return true
    end
  end
  
  return false
end

function EastRoadCommonDonateCell:onTouchEnded( x,y ) 
  for i,v in ipairs( self.ids) do
      local count = getToolCount(v) 
      if  touchInside(self.ui["m_sprBg"..i], x, y) and count > 0  then
          self.ui["m_sprDuihao"..i]:setVisible(true)
          CCSafeNotificationCenter:postNotification( "EastRoadCommonDonate_select",CCString:create(v))
          break
        end
  end
end


function EastRoadCommonDonateCell:setGray( node )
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


return EastRoadCommonDonateCell
