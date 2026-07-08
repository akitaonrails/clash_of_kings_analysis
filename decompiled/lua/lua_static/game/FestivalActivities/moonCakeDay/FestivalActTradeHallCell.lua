local FestivalActTradeHallCell = class("FestivalActTradeHallCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActTradeHallCell:create()
	local cell = FestivalActTradeHallCell.new()
    Drequire("game.FestivalActivities.moonCakeDay.FestivalActTradeHallCell_ui"):create(cell)
    return cell	
end
	
function FestivalActTradeHallCell:ctor()
	self.controller = require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr").getInstance()
	 self.leftTime = 0
end


function FestivalActTradeHallCell:refreshCell(info , idx)
	 ---头像
   self.uuid = info.uuid
   self.uid = info.uid
   self.request = info.requestTrade

   local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
  local myUid = playerInfo == nil and "" or  playerInfo:getProperty("uid")
   dump(info,"FestivalActTradeHallCell----")
   --如果是金币交易  不显示玩家
    self.ui.m_nodePic:removeAllChildren()
    if info.item2.itemId ~= "5"  or myUid == self.uid then
         --金币交易
          local sf = CCLoadSprite:call("getSF", info.playerPic..".png")
          local pic = "g044.png"
          if sf then
               pic = info.playerPic..".png"  

          end
          local image = CCLoadSprite:call("createSprite",pic)
          CCCommonUtilsForLua:call("setSpriteMaxSize", image, 84, true)
          self.ui.m_nodePic:addChild(image)
      

          local headImgNode = HFHeadImgNode:call("create")
          if CCCommonUtilsForLua:call("isUseCustomPic", info.playerPicver) then
              if headImgNode then
                  headImgNode:call("initHeadImgUrl2", self.m_nodePic, CCCommonUtilsForLua:call("getCustomPicUrl", info.uid, info.playerPicver), 1.0, 84, true)
              end
          end 

            self.ui.m_lbName:setString(info.name)   
         
    else
      --匿名玩家
        self.ui.m_lbName:setString(getLang("150687"))        
 
    end
	 
  


  
   

    self.ui.m_btnTrade:setEnabled(info.isCanTrade and self.uid ~= myUid)




      --奖励item
       local  function createItem( data,parentNode )  
            parentNode:removeAllChildren()      
          if data then
             local node = cc.Node:create()
              parentNode:addChild(node)
           

              local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
              parentNode:addChild(itemNumLabel)
              itemNumLabel:setAnchorPoint(1, 0.5)
              itemNumLabel:setPosition(cc.p(48,-40))


               LibaoCommonFunc.createItemInfoShow(data, node, 84, nil, itemNumLabel, nil, true)         

                 
          end
       end
    ---玩家提供的物品
    createItem(info.item1,self.ui.m_nodeItem1)
     createItem(info.item2,self.ui.m_nodeItem2)
   -- self.ui.m_nodeItem1:removeAllChildren()

	--LibaoCommonFunc.createItemInfoShow(info.item1, self.ui.m_nodeItem1, 84, nil, nil, nil, true)
	

    ---玩家需要的物品

     --self.ui.m_nodeItem2:removeAllChildren()
	--LibaoCommonFunc.createItemInfoShow(info.item2, self.ui.m_nodeItem2, 84, nil, nil, nil, true)


   if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end

	if info.leftTime >0 then 
		 self.leftTime = info.leftTime
          
		 self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		 self:onUpdateTime(dt)
	       end, 1, false))
          self:onUpdateTime(0)
	end


end


function FestivalActTradeHallCell:onUpdateTime(dt)
   self.leftTime =  self.leftTime - dt
	if   self.leftTime > 0 then
		 
		 self.ui.m_lbTime:setString(CC_SECTOA(self.leftTime))
		
		 
	else
		 self.leftTime = 0
		 self:getScheduler():unscheduleScriptEntry(self.entry1)
         self.entry1 = nil

          self.ui.m_lbTime:setString("00:00")         
          self.ui.m_btnTrade:setEnabled(false)

	end
end



function FestivalActTradeHallCell:onClickTradeBtn()
  local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
  local myUid = playerInfo == nil and "" or  playerInfo:getProperty("uid")
  if self.uid == myUid then
    -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100160"))
     return
  end
	self.ui.m_btnTrade:setEnabled(false)
  if self.request then
     self.request()
  else
     
     
     local cmd = self.controller.isTradeAll and "serverTrade.fastTrade" or nil
     self.controller:reqTrade(self.uuid,cmd)
  end
 
    
end







function FestivalActTradeHallCell:onEnter()
  
end

function FestivalActTradeHallCell:onExit()	


   if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end

end







return FestivalActTradeHallCell
