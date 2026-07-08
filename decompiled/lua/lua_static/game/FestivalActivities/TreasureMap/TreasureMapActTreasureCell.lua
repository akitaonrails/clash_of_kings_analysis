local TreasureMapActTreasureCell = class("TreasureMapActTreasureCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function TreasureMapActTreasureCell:create()
	local cell = TreasureMapActTreasureCell.new()
    Drequire("game.FestivalActivities.TreasureMap.TreasureMapActTreasureCell_ui"):create(cell)
    cell:registerTouch()
    return cell	
end
	
function TreasureMapActTreasureCell:ctor()
	 self.controller = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()
	 self.leftTime = 0
end

function TreasureMapActTreasureCell:registerTouch( ... )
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

function TreasureMapActTreasureCell:refreshCell(info , idx)

   self.index = idx
   self.info = info
   self.ui.m_selectSpr:setVisible(false)
    for i=1,3 do
         self.ui["m_node"..i]:setVisible(info[i] ~= nil)
         if info[i] then
          if self.info[i] ==  self.controller.curSelectItemId  then
            --显示选中状态
            self.ui.m_selectSpr:setVisible(true)
            local x, y = self.ui["m_node"..i]:getPosition()
            self.ui.m_selectSpr:setPosition(cc.p(x+85,y+71))
          end
          self.ui["m_nodeItem"..i]:removeAllChildren()  
          local item = self.controller.allMapData[info[i]]  
         
            LibaoCommonFunc.createItemInfoShow(item, self.ui["m_nodeItem"..i], 84, nil, nil, nil, true) 
            local text  = ""
            if self.controller.cellType == 0 then
               text = item.num
            elseif self.controller.cellType == 4 then
               text = getLang("561012")
            else
               text = 1
            end
            self.ui["m_numLabel"..i]:setString(text )


            self.ui["m_nodeUpgrade"..i]:setVisible(( self.controller.cellType == 0 )and item.num >= 4 and  item.quality < 5 )
           
            local frame = CCLoadSprite:call("getSF", self.controller:getItemBg(item.itemId))

            if frame then
              local bgSpr = self.ui["m_nodeItem"..i]:getChildByTag(GOODS_BG_TAG)
                bgSpr:setSpriteFrame(frame)
                bgSpr:setScale(1)
                bgSpr:setPositionY(5)
            end

         end

    end
 
     self:refreshSelectState()


end

function TreasureMapActTreasureCell:onTouchBegan( x,y )
  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_node"..i], x, y) then
      return true
    end
  end
  
  return false
end

function TreasureMapActTreasureCell:onTouchEnded( x,y )
 
  for i,v in ipairs( self.info) do
    if  touchInside(self.ui["m_node"..i], x, y)  then
        if self.controller.cellType == 4 then
             local reward = self.controller:getMapItemInfoByItemId(self.info[i])
             local view = Drequire("commonView.RewardListShowViewAll"):create({
                          fixedId = reward.fixed,
                          randomId = reward.random,
                          fixed = arrayToLuaTable(GlobalData:call("getCachedRewardData", reward.fixed)),
                          random = arrayToLuaTable(GlobalData:call("getCachedRewardData", reward.random))
                      })
              PopupViewController:addPopupView(view)
              GlobalData:call("checkAndRequestRewardData", reward.fixed)
              GlobalData:call("checkAndRequestRewardData", reward.random)

           break
        end

        if self.info[i] ==  self.controller.curSelectItemId  then
            return
        end

       self.ui.m_selectSpr:setVisible(false) 
       self.controller.curSelectItemId =  self.info[i]

       CCSafeNotificationCenter:postNotification("TreasureMapActTreasureCell_select_refresh")
       break
    end
  end
end






function TreasureMapActTreasureCell:onClickUpgrade(pSender, event)
   local tag = tolua.cast(pSender,"cc.Node"):getTag()
   if tag < 1 and tag > 3  then return end


  local view = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActUpgrade"):create( self.info[tag])
  PopupViewController:addPopupInView(view)
   

    
end



function TreasureMapActTreasureCell:refreshSelectState( ... )
   self.ui.m_selectSpr:setVisible(false)
   dump(self.controller.curSelectItemId,"refreshSelectState---self.controller.curSelectItemId-----")
    for i=1,3 do
         
         if  self.controller.curSelectItemId  ==   self.info[i] then
            self.ui.m_selectSpr:setVisible(true)
           local x, y = self.ui["m_node"..i]:getPosition()
            self.ui.m_selectSpr:setPosition(cc.p(x+85,y+71))
         end
    end
          
       
end



function TreasureMapActTreasureCell:onEnter()
    registerScriptObserver(self, self.refreshSelectState, "TreasureMapActTreasureCell_select_refresh") 
  
end

function TreasureMapActTreasureCell:onExit()	

    unregisterScriptObserver(self, "TreasureMapActTreasureCell_select_refresh")
  
end







return TreasureMapActTreasureCell