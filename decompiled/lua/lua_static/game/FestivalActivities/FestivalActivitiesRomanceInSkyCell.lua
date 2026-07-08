--拂晓作战活动界面  cell

local FestivalActivitiesRomanceInSkyCell = class("FestivalActivitiesRomanceInSkyCell", cc.TableViewCell)



local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRomanceInSkyCell_ui"

function FestivalActivitiesRomanceInSkyCell:create(info,ccb)
    local cell = FestivalActivitiesRomanceInSkyCell.new(info)
    local ccbui = ccb or default_ccb_ui
    Drequire(ccbui):create(cell, 0)  
    cell:refreshCell(info)
    return cell
end
function FestivalActivitiesRomanceInSkyCell:ctor()
    self.controller= require("game.FestivalActivities.FestivalActivitiesRomanceInSkyCtr").getInstance()
end
function FestivalActivitiesRomanceInSkyCell:refreshCell(info, idx)
    --if not info then return end
    self.info = info
   
    self.ui.m_nodeTitle:setVisible(info.title ~= nil)
    self.ui.m_nodeItem:setVisible(info.title == nil)

    if info.title then
      
         self.ui.m_nodeBg:removeAllChildren()
         self.ui.m_nodeBg:addChild(CCLoadSprite:call("createSprite",info.bgPic))
         self.ui.m_sprArow:setVisible(info.openFlag < 2)
        if info.openFlag < 2 then
            local rotation = info.openFlag == 1 and 90 or 0
            self.ui.m_sprArow:setRotation(rotation)
        end
        
         self.ui.m_lbTitle:setString(getLang(info.title))
         
    else
      
       
        for i=1,4 do
           
              local reward = self.controller.rewards[info[i]]
              self.ui["m_itemNode"..i]:setVisible(reward ~= nil)
              if reward then
                  local rwdData = GlobalData:call("getCachedRewardData",reward.rewardId)
                  rwdData = arrayToLuaTable(rwdData) 
                  self.ui["m_iconNode"..i]:removeAllChildren()
                    if next(rwdData) ~= nil then
                       
                        reward.item ={itemId = rwdData[1].value.id,num = rwdData[1].value.num,type = 0 }
                        LibaoCommonFunc.createItemInfoShow(reward.item, self.ui["m_iconNode"..i], 80, nil, nil, nil, true) 
                        self.ui["m_numLabel"..i]:setString(reward.item.num)
                    end
                   self.ui["m_lbpro"..i]:setString(reward.remainNum.."/"..reward.num)
                   if reward.status == 1 then
                      self:setGray(self.ui["m_iconNode"..i])
                   end
              end
        end
    end
   
end
function FestivalActivitiesRomanceInSkyCell:setGray( node )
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
function FestivalActivitiesRomanceInSkyCell:touchFunc()
    if  self.info.title and self.info.openFlag < 2 then
        self.info.openFlag = self.info.openFlag == 1 and 0 or 1
         local rotation =  self.info.openFlag == 1 and 90 or 0
         self.ui.m_sprArow:setRotation(rotation)
         
         if self.controller.titleData[self.info.color] then
            self.controller.titleData[self.info.color].openFlag = self.info.openFlag
            self.controller:refreshRewardData()  
         end
       
    end
end


return FestivalActivitiesRomanceInSkyCell