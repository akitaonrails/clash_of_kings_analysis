local SkyTreeDonateCell = class("SkyTreeDonateCell", function()
    return CCTableViewCell:new() 
end)

function SkyTreeDonateCell:create()
  local view = SkyTreeDonateCell.new()
  Drequire("game.WelfareIntegrate.SkyTree.SkyTreeDonateCell_ui"):create(view, 0)
  view:registerTouch()
  return view
end

function SkyTreeDonateCell:refreshCell(view, ids, idx )
  self.m_view = view
  self.ctrl = require("game.WelfareIntegrate.SkyTree.SkyTreeController").getInstance()
  self.ids = ids
  for i=1,5 do
    local item = self.ids[i]
    self.ui["m_itemNode"..i]:setVisible(item ~= nil)
    self.ui["m_selectSpr"..i]:setVisible(false)
    if item then
      local itemId = item.id
      self.ui["m_selectSpr"..i]:setVisible(item.select)
      local iconNode = self.ui["m_iconNode"..i]
      iconNode:removeAllChildren()
      local data = {type = 0,itemId = itemId,num = getToolCount(itemId)}
      LibaoCommonFunc.createItemInfoShow(data,  iconNode, 76, nil, nil, nil, true, nil, nil, {notShowBoxDetail=true})
      self.ui["m_numLabel"..i]:setString(data.num)
      if data.num == 0 then
        self:setGray(iconNode)
      end
    end
  end
end

function SkyTreeDonateCell:registerTouch( ... )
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

function SkyTreeDonateCell:onTouchBegan( x,y )
  for i,v in ipairs( self.ids) do
    if  touchInside(self.ui["m_sprBg"..i], x, y) then
        return true
    end
  end
  
  return false
end

function SkyTreeDonateCell:onTouchEnded( x,y ) 
  if self.ctrl:isDonateFull() then
    return
  end

  for i,v in ipairs( self.ids) do
      local count = getToolCount(v.id) 
      if  touchInside(self.ui["m_sprBg"..i], x, y) and count > 0  then
        if count == 1 then
          local dict = CCDictionary:create()
          dict:setObject(CCString:create(v.id), "itemId")
          dict:setObject(CCInteger:create(1), "num")
          CCSafeNotificationCenter:postNotification( "SkyTreeDonate_select", dict)
        else
          self:popUseItemSelect(v.id, v, i)
        end
        break
      end
  end
end

function SkyTreeDonateCell:popUseItemSelect(itemId, info, index)
  local count = getToolCount(itemId) 
  count = math.min(count, self.m_view:getCanDonateNum(itemId))
  local  data = {}
  data.itemId = itemId
  data.minNum = math.min(count,1)
  data.maxNum = count
  data.content = "52665776"
  data.contentNum = 1
  data.btn1Name = getLang("350241")
  data.btn2Name = getLang("101274")

  data.okCallBack = function (num)
    info.select = true
    self.ui["m_selectSpr"..index]:setVisible(true)
    local curView = PopupViewController:call("getCurrentPopupView")  
    PopupViewController:call("removePopupView", curView)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(itemId), "itemId")
    dict:setObject(CCInteger:create(num), "num")
    CCSafeNotificationCenter:postNotification( "SkyTreeDonate_select",dict)
  end

  data.cancelCallBack = function ( ... )		
    local curView = PopupViewController:call("getCurrentPopupView")  
    PopupViewController:call("removePopupView", curView)
  end

  local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data, "game.WelfareIntegrate.SkyTree.SkyTreeUseItemSelectUI_ui")
  PopupViewController:addPopupView(view)     
end

function SkyTreeDonateCell:setGray( node )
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

function SkyTreeDonateCell:setSelect(select)
  for i=1,5 do
    self.ui["m_selectSpr"..i]:setVisible(select)
  end
end

return SkyTreeDonateCell
