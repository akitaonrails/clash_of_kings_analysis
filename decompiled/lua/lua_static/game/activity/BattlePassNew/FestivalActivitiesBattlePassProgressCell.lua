--[[ 
    领主试炼单元格
 ]]
local FestivalActivitiesBattlePassProgressCell = class("FestivalActivitiesBattlePassProgressCell",function()
    return CCTableViewCell:new()
end)

function FestivalActivitiesBattlePassProgressCell:create()
    local cell = FestivalActivitiesBattlePassProgressCell.new()
    Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassProgressCell_ui"):create(cell)
    return cell	
end

function FestivalActivitiesBattlePassProgressCell:ctor()
	self.controller = require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()
end

function FestivalActivitiesBattlePassProgressCell:refreshCell(info , idx)
        self.level = info.level
        ---底
        --self.ui.m_nodeDi:setVisible(info.level == 0 )
         self.ui.m_nodeScoreDi:setVisible(info.level ~= 0 )

        self.ui.m_sprTaiziFree:setVisible(info.freeReward ~= nil)
        self.ui.m_sprTaiziPay:setVisible(info.payReward ~= nil)
      
        --self.ui.m_sprStairs:setFlippedX(info.level%2 == 0)
       
        --领取按钮
        self.ui.m_getFreeButton:setVisible(info.freeReward ~= nil)
        self.ui.m_getPayButton:setVisible(info.payReward ~= nil)

        self.ui.m_getFreeButton:setEnabled(info.freeState > 0 and info.freeState == 1 )
        self.ui.m_getPayButton:setEnabled(info.payState >0 and info.payState == 1 )
        local freeBtnTitle = info.freeState == 2 and getLang("164236") or getLang("164234")
        local payBtnTitle = info.payState == 2 and getLang("164236") or getLang("164234")
        self.ui.m_lbGetFree:setVisible(info.freeReward ~= nil)
        self.ui.m_lbGetPay:setVisible(info.payReward ~= nil)
        self.ui.m_lbGetPay:setString(payBtnTitle)
        self.ui.m_lbGetFree:setString(freeBtnTitle)
        self.ui.m_lbGetFree:setColor(self.ui.m_getFreeButton:isEnabled() and cc.c3b(0, 255, 0) or cc.c3b(200, 200, 200))
        self.ui.m_lbGetPay:setColor(self.ui.m_getPayButton:isEnabled() and cc.c3b(0, 255, 0) or cc.c3b(200, 200, 200))
       ---最大等级
       --self.ui.m_bgPic:setVisible(info.level < self.controller.maxLevel)
       --self.ui.m_sprStairs:setVisible(info.level < self.controller.maxLevel)
        self.ui.m_lvbg1:setVisible(self.controller.level >= info.level)
        self.ui.m_lvbg:setVisible(self.controller.level < info.level)
        --self.ui.m_sprProgress:setVisible(self.controller.level >= info.level)
        --self.ui.m_sprProgress:setScaleY(self.controller.level == info.level and 0.5 or 1)

        --  积分  进度
         self.ui.m_lbScore:setVisible(info.curLevelPoint~= 0)
        self.ui.m_lbScore:setString(info.curLevelPoint)
        --self.ui.m_sprScore:setVisible( info.curLevelPoint ~= 0 and self.controller.level >= info.level)
        self.ui.m_sprPoint:setVisible(info.curLevelPoint ~= 0)
        self.ui.m_btnLock:setVisible( not self.controller.isVipUnlock)
        self.ui.m_blackBg:setVisible(self.controller.level < info.level)
        ---进度 计算
        local progress = 0
      --   local targetPoint = info.point + info.curLevelPoint
    	 -- if self.controller.exp  >=  targetPoint then
    	 --      progress = 1
      --    elseif  self.controller.exp -  info.curLevelPoint < targetPoint and self.controller.exp -  info.curLevelPoint > 0 then
    	 --      progress = ( self.controller.exp - info.curLevelPoint) /info.point
      --    end
      local up = 0.76
      local down = 0.2
      if self.controller.level > info.level then
           progress = 1
      elseif self.controller.level == info.level then
          progress = self.controller.exp / info.point * (down+1-up) + up
      end
        
       Dprint("progress-----",progress,self.controller.exp,info.curLevelPoint,info.point,info.level)

       CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_floor",CCInteger:create(info.level))
       self.ui.m_sprProgress:setScaleY(progress)
        --self.ui.m_sprProgress:setScaleY(progress)
        self.ui.m_lbLevel:setString(info.level)
        self.ui.m_lbLevel:setColor(self.controller.level >= info.level and cc.c3b(254, 242, 170) or cc.c3b(0, 0, 0))
        if info.level == 1 then
            self.ui.m_lbLevel:setPositionX(-6)
        else
            self.ui.m_lbLevel:setPositionX(-2)
        end
        --奖励item
       local  function createItem( data,parentNode )  
            parentNode:removeAllChildren()     	
	       	if data then
	       	   local node = cc.Node:create()
               parentNode:addChild(node)
	       	   local itemData = {}
	       	    itemData.type =  data.type
	        	itemData.itemId = data.itemId
	            itemData.num  = data.itemNum
                itemData.hot = data.hot

                local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
                parentNode:addChild(itemNumLabel)
                itemNumLabel:setAnchorPoint(1, 0.5)
                itemNumLabel:setPosition(cc.p(48,-40))


	             LibaoCommonFunc.createItemInfoShow(itemData, node, 78, nil, itemNumLabel, nil, true)

	            
                    local frame = CCLoadSprite:call("getSF", self:getItemBg(itemData.itemId,itemData.type))
                    if frame then
                        node:getChildByTag(GOODS_BG_TAG):setSpriteFrame(frame)
                        node:getChildByTag(GOODS_BG_TAG):setScale(1)
                        node:getChildByTag(GOODS_BG_TAG):setPositionY(-15)
                    end

                    -- --特效
                    if itemData.hot then
                        local params = {}
                        --params.tblParticles = self:getItemParticle(itemData.itemId,itemData.type)
                        params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
                        params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
                        params.isCreateNewParNode = true
                        params.scale =1

                        parentNode:addChild(createParticlesNode(params))
                    end
	       	end
       end
       createItem(info.freeReward,self.ui.m_nodeItemFree)
       createItem(info.payReward,self.ui.m_nodeItemPay)     
end

function FestivalActivitiesBattlePassProgressCell:onGetFreeButtonClick( ... )
    self.controller:reqGetLevelRewardData( self.controller.activityId, 1,self.level,0)
end

function FestivalActivitiesBattlePassProgressCell:onGetPayButtonClick( ... )
    self.controller:reqGetLevelRewardData( self.controller.activityId, 1,self.level,1)
end

function FestivalActivitiesBattlePassProgressCell:onClickLockBtn()
    if self.controller.isVipUnlock then      
        return
    end
    local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassPayView"):create(self.controller)
    PopupViewController:addPopupView(view)
end

--【Awen】点击锁
function FestivalActivitiesBattlePassProgressCell:onClickBtnLock()
    if not self.controller.isVipUnlock then
        local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassPayView"):create(self.controller)
        PopupViewController:addPopupView(view) 
    end
end

function FestivalActivitiesBattlePassProgressCell:getItemBg(itemId,type)
    local color = self.controller:getItemColor(itemId,type) 
    local image = {"BG_Guozhan_item_1.png","BG_Guozhan_item_2.png","BG_Guozhan_item_3.png","BG_Guozhan_item_4.png", "BG_Guozhan_item_5.png","BG_Guozhan_item_6.png"}
    return image[color+1] ==nil and "BG_Guozhan_item_1.png" or image[color+1]
end

function FestivalActivitiesBattlePassProgressCell:getItemParticle(itemId,type)
    local particles = {}
    local color = self.controller:getItemColor(itemId,type)
    if color ~=0 then
         for i=1,3 do
          
          local str = "DragonCristal_"..color.."_"..(i-1)..".plist"
            table.insert(particles,str)
         end
    end
    return  particles        
end

return FestivalActivitiesBattlePassProgressCell