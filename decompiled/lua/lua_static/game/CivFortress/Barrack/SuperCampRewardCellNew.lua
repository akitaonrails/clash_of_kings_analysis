--超级营地奖励说明cell

local SuperCampRewardCellNew = class("SuperCampRewardCellNew", function()
    return CCTableViewCell:new() 
end)

function SuperCampRewardCellNew:create(size)
    local view = SuperCampRewardCellNew.new()
   
    Drequire("game.CivFortress.Barrack.SuperCampRewardCellNew_ui"):create(view, 0,size)
    return view
end

function SuperCampRewardCellNew:refreshCell(info, idx)
  
	self.info = info

    self.ui.m_tagLabel1:setString(getLang(info.title))
    self.ui.m_ItemNode:removeAllChildren()
  
    local rwd = GlobalData:call("getCachedRewardData", info.rewardId)
  
     if rwd then
        local rwdData = arrayToLuaTable(rwd)  
        self:createItem(rwdData, self.ui.m_ItemNode)
     end  

end

function SuperCampRewardCellNew:createItem(rwdData,parent)
    if next(rwdData) == nil then return end
    local LINE = 6
    for index, value in ipairs(rwdData) do
        -- body
       
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell(value)
        item:setAnchorPoint(ccp(0, 1))
        item:setScale(1.2)
        parent:addChild(item)
        local size = item:getContentSize() 
        local x = (index - 1) % LINE * size.width 
        local y = 0 - math.floor((index - 1) / LINE) * size.height 
        item:setPosition(cc.p(x,y))
    end
    
end


function SuperCampRewardCellNew:onEnter()
   
end
function SuperCampRewardCellNew:onExit()
    
end

return SuperCampRewardCellNew