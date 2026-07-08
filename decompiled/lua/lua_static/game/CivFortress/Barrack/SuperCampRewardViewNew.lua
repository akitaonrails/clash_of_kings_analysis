--超级营地奖励说明
local SuperCampRewardViewNew = class("SuperCampRewardViewNew", function()
    return PopupBaseView:create()
end)
function SuperCampRewardViewNew:ctor(info)

end
function SuperCampRewardViewNew:create(info)
    local view = SuperCampRewardViewNew.new()
    Drequire("game.CivFortress.Barrack.SuperCampRewardViewNew_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end
function SuperCampRewardViewNew:initView(info)
   
    self:registerTouchFuncs()
    self.ui.m_titleLabel:setString(getLang("681452")) -- 103845=攻打奖励

    local lastTimes, totalTimes = self:getRewadTimeCount()

    self.ui.m_desLabel11:setString(getLang("101519") .. " " .. totalTimes) -- 101519=总奖励次数
    self.ui.m_desLabel21:setString(getLang("150272", tostring(lastTimes))) -- 150272=剩余奖励：{0}
    -- self.ui.m_tipsLabel:setString(getLang("650259"))

    local iconNode = self:getIconNode()
    self.ui.m_picNode:addChild(iconNode)

   

    --tableview
    local tv = tolua.cast(self.ui.m_rewardsTableView, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
    tv:registerScriptHandler(function(tab, idx) 
        return self:tableCellAtIndex(view, idx) end, 
        cc.TABLECELL_SIZE_AT_INDEX)  
    tv:registerScriptHandler(function(tab, idx) 
        return self:tblCellSizeForTable(view, idx) end, 
        cc.TABLECELL_SIZE_FOR_INDEX)  
    self:initRewardData(info)
    self:getRewardBack()
    self:createDesc(getLang("683068"))
    return true
end
function SuperCampRewardViewNew:initRewardData(info)
     --获得全部奖励
     self.rewards = {}
     local kill_reward = ""
     if info.kill_reward then
        local temp = string.split(info.kill_reward,"|")
        local temp1 = string.split(temp[1],";")
        kill_reward = temp1[2]
     end
     local rewardsIds = {kill_reward,info.kill_reward_extra,info.attack_reward}
    
     if info.alliance_reward then
         table.insert(rewardsIds,info.alliance_reward )
     end
  
     --rewardsIds = {"256404","230986","255484","256404"}
     local dialogs = {"683069","683070","683071","624045"}
     for i = 1, #rewardsIds do
         local data = {rewardId = rewardsIds[i],title = dialogs[i] or ""}
         table.insert(self.rewards,data)
     end
end
function SuperCampRewardViewNew:tblCellSizeForTable(tab, idx)
    local index = idx + 1
    
    local info = self.rewards[index]
    local raw = 1
    local rwd = GlobalData:call("getCachedRewardData", info.rewardId)
    if rwd then
        rwd = arrayToLuaTable(rwd)  
        local len = next(rwd) == nil and 1 or #rwd 
        raw = math.ceil((len )/6 )
    end

    local width, height = 580, 60 + raw* 94
    
    return width,height
end

function SuperCampRewardViewNew:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local info = self.rewards[index]
    local width,height = self:tblCellSizeForTable(tab, idx)
    local cellClass = Drequire("game.CivFortress.Barrack.SuperCampRewardCellNew")
    local cell = cellClass:create(cc.size(width,height))
    cell:refreshCell(info, idx)
    return cell
end

function SuperCampRewardViewNew:getIconNode()
    local pack, ani = Drequire("game.Battlefield.SuperCampController").getInstance():getCampSkinConfig()

    CCLoadSprite:call("loadDynamicResourceByName", pack)

    local node = AvatarController:getInstance():createNodeByAvatarConfig(ani, -120, -70)
    if not node then
        node = cc.Node:create()
        local spr = CCLoadSprite:call("createSprite", "yingdi.png")
        CCCommonUtilsForLua:setSpriteMaxSize(spr, 150, false)
        node:addChild(spr)
    else
        node:setScale(0.4)
    end
    return node
end

function SuperCampRewardViewNew:getRewardBack()
    local list = {}
     for i, v in ipairs(self.rewards) do
        local rewardId = v.rewardId
         local rwd = GlobalData:call("getCachedRewardData", rewardId)
          if rewardId ~= "" and not rwd then
            table.insert(list,rewardId)
          end
     end
     if next(list) ~= nil then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
     else
        
        self.ui:setTableViewDataSource("m_rewardsTableView",self.rewards)
     end
    
end
function SuperCampRewardViewNew:createDesc(desc)
    if not self.ui.m_nodeDesc then return end
    self.scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    self.scrollView:setViewSize(viewSize)
    self.scrollView:setPosition(CCPoint(0,0))
    self.scrollView:setScale(1.0)
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.scrollView:setClippingToBounds(true)
    self.scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(self.scrollView)  
    
    local desLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 20, cc.size(viewSize.width,0))
	desLabel:setColor(cc.c3b(236, 220, 170))
   
    self.scrollView:addChild(desLabel)
    self.scrollView:setContentSize(desLabel:getContentSize())
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - desLabel:getContentSize().height))

end

function SuperCampRewardViewNew:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end
function SuperCampRewardViewNew:onTouchMoved(x, y)

end
function SuperCampRewardViewNew:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    end
end

function SuperCampRewardViewNew:getRewadTimeCount()
    local ins = Drequire("game.Battlefield.SuperCampController").getInstance()
    local lastTimes = ins:getLastAttackTimes()
    local totalTimes = ins:getTotalAttackTImes()
    return lastTimes, totalTimes
end

function SuperCampRewardViewNew:onClickDesc()
     local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("650259"))
     PopupViewController:call("addPopupView", view)
 end
function SuperCampRewardViewNew:onEnter()
  
   
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function SuperCampRewardViewNew:onExit()
  
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
return SuperCampRewardViewNew

