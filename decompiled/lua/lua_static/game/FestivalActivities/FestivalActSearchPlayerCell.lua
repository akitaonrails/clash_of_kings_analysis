---搜索的领主信息cell
local FestivalActSearchPlayerCell = class("FestivalActSearchPlayerCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)

function FestivalActSearchPlayerCell:create()
	local cell = FestivalActSearchPlayerCell.new()
    Drequire("game.FestivalActivities.FestivalActSearchPlayerCell_ui"):create(cell)
    cell:registerTouch()
    return cell	
end
	

function FestivalActSearchPlayerCell:registerTouch( ... )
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
   self.ui.m_touchLayer:setSwallowsTouches(true)

end

function FestivalActSearchPlayerCell:refreshCell(info)
 
  self.info = info
  for i=1,3 do
       self.ui["m_node"..i]:setVisible(info[i] ~= nil)
       self.ui["m_headIcon"..i]:removeAllChildren()
       if info[i] then
          local item = info[i]
          -- local pic = ""
          -- if GeneralManager:call("isSpeIcon", item.pic) then
          --      pic = "g044_middle.png"
          -- else
          --     pic = item.pic.."_middle.png";
          -- end

          local pic = CCCommonUtilsForLua:call("getGeneralMiddleIcon", item.pic)

           local picSpr = CCLoadSprite:call("createSprite", pic)
           picSpr:setScale(0.8)
           self.ui["m_headIcon"..i]:addChild(picSpr)
           self.ui["m_nameTxt"..i]:setString(item.name)
           self.ui["m_powerValue"..i]:setString(CC_CMDITOAL(tonumber(item.power)))
           if item.abbr then
               self.ui["m_offLineTime"..i]:setString(item.abbr)
            else
              self.ui["m_offLineTime"..i]:setString(CCCommonUtilsForLua:call("getLanguageFNByLocalSN",item.lang or ""))
           end
           
       end
         
  end

end


function FestivalActSearchPlayerCell:onTouchBegan( x,y )
  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_clickNode"..i], x, y) then
      return true
    end
  end
  
  return false
end

function FestivalActSearchPlayerCell:onTouchEnded( x,y )

  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_clickNode"..i], x, y) then
        local dict = CCDictionary:create()
         dict:setObject(CCString:create(v.name), "name")
         dict:setObject(CCString:create(v.uid), "uid")
         CCSafeNotificationCenter:postNotification("FestivalActSearchPlayerCell_touch",dict)
     end
  end
end



return FestivalActSearchPlayerCell
