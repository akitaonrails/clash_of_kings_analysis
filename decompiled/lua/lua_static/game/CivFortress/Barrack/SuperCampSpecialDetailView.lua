--6级超级营地 守军详情
local CampDetailView = Drequire("game.CivFortress.Barrack.CampDetailView")
local SuperCampSpecialDetailView = class("SuperCampDetailView", CampDetailView)

function SuperCampSpecialDetailView:create(info)
    local view = SuperCampSpecialDetailView.new()
    Drequire("game.CivFortress.Barrack.CampDetailView_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end
function SuperCampSpecialDetailView:initView(info)
    self.super.initView(self, info)
    self.ui.m_lv6camp:setVisible(true)
    self.m_info = info

    self.ui.m_attackDescLable:setVisible(false)
    self.ui.m_attackDescLable:setString("TODO")
    if tonumber(info.state) == 2 and info.recoverTime and tonumber(info.recoverTime) / 1000 > getTimeStamp() then
        local function updateTimeLabel()
            local diff = tonumber(info.recoverTime) / 1000 - getTimeStamp()
            if diff >= 0 then
                self.ui.m_recoverTimeLabel:setString(getLang("650257", format_time(diff)))
            else
                self.ui.m_recoverTimeLabel:setVisible(false)
            end
        end
        self.ui.m_recoverTimeLabel:setVisible(true)
        updateTimeLabel()

        if self.recoveTimer then
            XEvtTimer:cancelTimer(self.recoveTimer)
        end
        self.recoveTimer = XEvtTimer:intervalTimer(0.5, updateTimeLabel)
    end
    for i = 1, 3 do
       self.ui["m_lbNum"..i]:setString(self.numDesc[i])
    end
end

function SuperCampSpecialDetailView:onCleanup()
    if self.recoveTimer then
        XEvtTimer:cancelTimer(self.recoveTimer)
    end
end

function SuperCampSpecialDetailView:initConfig()
    local data =  self.m_info
  
    if data.npc then
        self.m_data = string.split(data.npc, "|")
    else
        self.m_data = {}
    end
    self.firstReward = data.attack_reward
    self.hero = data.hero
    self.hero_level = data.hero_level
    --6级超级营地 奖励展示
    if data.kill_reward and data.attack_reward then
        self.rewardIds = {}
        self.numDesc = {}
        --处理字符串 获得rewardID
        local function func(str)
            -- str = (0-2;reward|3-6;reward|7-9;reward)
            local temp = string.split(str,"|")
            for i, v in ipairs(temp) do
                local reward = string.split(v,";")
                if #reward > 1 then
                    table.insert(self.rewardIds,reward[2])
                end
                
                table.insert(self.numDesc,reward[1])
                
            end
        end
        func(data.kill_reward)
        func(data.attack_reward)
    end
end


function SuperCampSpecialDetailView:initRewardList()

    if #self.rewardIds == 0 then return end
    for i, v in ipairs(self.rewardIds) do
        if not self["isRWCreated"..i] then
            local rwd = GlobalData:call("getCachedRewardData", v)
            if rwd then
                local rwdData = arrayToLuaTable(rwd)
                if #rwdData > 0 then
                   self:createRewardList( rwdData,self.ui["m_nodeRw"..i])
                   self["isRWCreated"..i] = true
                end
            else
                GlobalData:call("checkAndRequestRewardData", v)
            end
        end
    end 

end
function SuperCampSpecialDetailView:createRewardList(rwdData,parent)
    
    for i, v in ipairs(rwdData) do
        local cell = Drequire("game.CivFortress.Barrack.CampIconCell"):create()
        cell:setData(v)
        cell:setScale(0.6)
        cell:ignoreAnchorPointForPosition(false)
        cell:setAnchorPoint(cc.p(0.5,0))
        local size = cell:getContentSize()
        
        local x = size.width * 0.5 * (i - 1)
        
        cell:setPosition(cc.p(x,0))
        parent:addChild(cell)

        if i == 4 then -- 最多显示4个
            break
        end
    end
end
function SuperCampSpecialDetailView:createHero()
    
    local hero = Drequire("game.CivFortress.Barrack.CampDetailHeroCell"):create()
    self.scrollView:addChild(hero)
    hero:setPosition(cc.p((hero:getContentSize().width),self.totalH))
    hero:setData(self.hero, self.hero_level)

    --创建加成
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "super_camp_reward", "k1") 
    --k1 = "52034804;25|222038"
    local temp = string.split(k1,"|")
    local desc = ""
    for i, v in ipairs(temp) do
        local dialog = string.split(v,";")
         desc = desc .. getLang(dialog[1],dialog[2] or "")
         if i ~= #temp then
            desc = desc.. "\n"
         end
    end
    self.ui.m_lbHeroBuff:setString(desc)
    self.ui.m_lbHeroBuff:removeFromParent()
    self.scrollView:addChild(self.ui.m_lbHeroBuff)
    self.ui.m_lbHeroBuff:setPosition(cc.p(hero:getContentSize().width*2,self.totalH + (hero:getContentSize().height - self.ui.m_lbHeroBuff:getContentSize().height)/2))

    self.totalH = self.totalH + hero:getContentSize().height
   

end
function SuperCampSpecialDetailView:onEnter()
    registerScriptObserver(self, self.initRewardList, MSG_GET_REWARD_DETAIL_BACK)
end

function SuperCampSpecialDetailView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end
return SuperCampSpecialDetailView