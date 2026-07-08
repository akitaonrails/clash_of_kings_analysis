local FestivalActivitiesBattlePassNewCell = class("FestivalActivitiesBattlePassNewCell", cc.TableViewCell)

local gridNum = 3
local pTable = 
{
    "chun_xing1",
    "chun_xing1",
    "chun_xing2",
    "chun_xing3",
    "chun_xing3",
    "chun_xing2",
    "chun_xing2",
}

function FestivalActivitiesBattlePassNewCell:create()
    local cell = FestivalActivitiesBattlePassNewCell.new()   
    Drequire("game.FestivalActivities.FestivalActivitiesBattlePassNewCell_ui"):create(cell, 0)   
    return cell
end
function FestivalActivitiesBattlePassNewCell:ctor()
    self.controller= require("game.FestivalActivities.FestivalActivitiesBattlePassController").getInstance()
end
function FestivalActivitiesBattlePassNewCell:refreshCell(level, idx)
    local info = self.controller.levelData[level]
    if not info then return end
    self.info = info
    self.ui.m_lvTxt:setString("Lv."..tostring(info.level))     
    self.ui.m_lockMask:setVisible(not self.controller.isUnlock)
    self.ui.m_currentLvSp:setVisible(self.controller.level == info.level)    
    self.ui.m_redDotSpr:setVisible(self.controller:isCanGetReward(info.level))   
    self:getRewardback()
   
end
function FestivalActivitiesBattlePassNewCell:getRewardback()    
    local list = {}
    local  rewardData = {}
   for i = 1, #self.info.rewardId do      
        local rwdData = GlobalData:call("getCachedRewardData",self.info.rewardId[i])
        rwdData = arrayToLuaTable(rwdData)   
        if rwdData and #rwdData > 0 then
            local endIndex = i == 1 and 1 or 2             
            for j=1,endIndex do
                if rwdData[j] then
                    local data = {}
                    data.itemId = rwdData[j].value.id
                    data.type = 0
                    data.num =   rwdData[j].value.num
                    table.insert(rewardData,data)
                end            
            end           
        else
          table.insert(list,self.info.rewardId[i])
        end
       
   end
  
   if #list > 0 then
       GlobalData:call("shared"):call("requestMultiRewardData", list)
   end 
    for i = 1, 3 do       
        self.ui["m_itemNode"..i]:setVisible(rewardData[i] ~= nil )
        if rewardData[i] then 
            self.ui["m_iconNode"..i]:removeAllChildren()           
            LibaoCommonFunc.createItemInfoShow(rewardData[i], self.ui["m_iconNode"..i], 65, nil, nil, nil, true)              
           
            self.ui["m_numLabel"..i]:setString(rewardData[i].num) 
            if i == 1 then
                self.ui["m_spGet"..i]:setVisible( self.info.isGetReward) 
            else
                self.ui["m_spGet"..i]:setVisible( self.info.isGetUpReward) 
            end
           
        end        
    end
end
function FestivalActivitiesBattlePassNewCell:onEnter()
    registerScriptObserver(self,self.getRewardback,"MSG_GET_MULTY_REWARD_DETAIL_BACK")	
end
function FestivalActivitiesBattlePassNewCell:onExit()
    unregisterScriptObserver(self,"MSG_GET_MULTY_REWARD_DETAIL_BACK") 
end
function FestivalActivitiesBattlePassNewCell:getCellLevel()
     return self.info and self.info.level or 0
end

function FestivalActivitiesBattlePassNewCell:addEffect()
    self.ui.m_nodeEffect:setVisible(true)
    local spine =  utils.createSpineAnimation("sk_bp_chosebox.atlas","bp_chosebox.json")
    if spine then 
        spine:setAnimation(0, "animation", true)
        spine:setScale(1.02)
        self.ui.m_pNode7:addChild(spine)
    end 
    -- local rootPath =  CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    -- for index, pName in ipairs(pTable) do
    --     if self.ui["m_pNode" .. index] then          
    --         local plistPath = rootPath .. "skinparticle/" .. pName .. ".plist"
    --         local particle = ParticleController:call("createParticleForLua", plistPath)
    --         self.ui["m_pNode" .. index]:addChild(particle)
    --     end
    -- end
    
end


return FestivalActivitiesBattlePassNewCell