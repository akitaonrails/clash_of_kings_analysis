--拂晓作战活动界面  cell

local FestivalActivitiesFoXiaoBattleCell = class("FestivalActivitiesFoXiaoBattleCell", cc.TableViewCell)



local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesFoXiaoBattleCell_ui"

function FestivalActivitiesFoXiaoBattleCell:create(info)
    local cell = FestivalActivitiesFoXiaoBattleCell.new(info)   
    Drequire(default_ccb_ui):create(cell, 0)  
    cell:refreshCell(info)
    return cell
end
function FestivalActivitiesFoXiaoBattleCell:ctor()
    self.controller= require("game.FestivalActivities.FestivalActivitiesFoXiaoBattleCtr").getInstance()
end
function FestivalActivitiesFoXiaoBattleCell:refreshCell(info, idx)
    --if not info then return end
    self.info = info
   
    self.ui.m_nodeTitle:setVisible(info.title ~= nil)
    self.ui.m_nodeItem:setVisible(info.title == nil)

    if info.title then
      
         self.ui.m_nodeBg:removeAllChildren()
         self.ui.m_nodeBg:addChild(CCLoadSprite:call("createSprite",info.bgPic))
         local rotation = info.openFlag == 1 and 90 or 0
         self.ui.m_sprArow:setRotation(rotation)
         self.ui.m_lbTitle:setString(getLang(info.title))
    else
      
       
        for i=1,4 do
              local reward = self.controller.rewards[info[i]]
            
              self.ui["m_itemNode"..i]:setVisible(reward ~= nil)
              if reward then
                   self.ui["m_iconNode"..i]:removeAllChildren()
                   LibaoCommonFunc.createItemInfoShow(reward.item, self.ui["m_iconNode"..i], 80, nil, nil, nil, true) 
                   self.ui["m_numLabel"..i]:setString(reward.item.num)
                   if reward.status == 1 then
                      self:setGray(self.ui["m_iconNode"..i])
                   end
              end
        end
    end
   
end
function FestivalActivitiesFoXiaoBattleCell:setGray( node )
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
function FestivalActivitiesFoXiaoBattleCell:touchFunc()
    if  self.info.title then
       
         self.info.openFlag = self.info.openFlag == 1 and 0 or 1
         local rotation =  self.info.openFlag == 1 and 90 or 0
         self.ui.m_sprArow:setRotation(rotation)
         
         if self.controller.titleData[self.info.color] then
            self.controller.titleData[self.info.color].openFlag = self.info.openFlag
            self.controller:refreshRewardData()  
         end
       
    end
end


return FestivalActivitiesFoXiaoBattleCell