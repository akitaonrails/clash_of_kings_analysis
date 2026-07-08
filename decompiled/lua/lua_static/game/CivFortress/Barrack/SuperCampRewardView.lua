require("game.CommonPopup.ActivityDetailBase")

local SuperCampRewardView = class("SuperCampRewardView",
function()
    return PopupBaseView:create()
end)

function SuperCampRewardView:create(info)
    local view = SuperCampRewardView.new()
    Drequire("game.CivFortress.Barrack.SuperCampRewardView_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end

function SuperCampRewardView:initView(info)

    self.m_info = info
    self:registerTouchFuncs()
    self:initNodeEvent()

    self.ui.m_titleLabel:setString(getLang("2910563")) -- 103845=攻打奖励

    local lastTimes, totalTimes = self:getRewadTimeCount()

    self.ui.m_desLabel11:setString(getLang("101519") .. " " .. totalTimes) -- 101519=总奖励次数
    self.ui.m_desLabel21:setString(getLang("150272", tostring(lastTimes))) -- 150272=剩余奖励：{0}
    -- self.ui.m_tipsLabel:setString(getLang("650259"))

    local iconNode = self:getIconNode()
    self.ui.m_picNode:addChild(iconNode)

    local node = ActivityScrollLabelwidget.new(getLang("650259")
        , self.ui.m_labelNode:getContentSize(), cc.TEXT_ALIGNMENT_LEFT)
    self.ui.m_labelNode:addChild(node)

    self:refreshTableView()

end

function SuperCampRewardView:refreshTableView()
    local data = self:getData()
    local alliance_reward = data.alliance_reward
    local attack_reward = data.attack_reward
    local total_reward = data.total_reward

    local rwdMap = {}

    local function doRefresh()
        local list = {}
        for i = 1, 3 do
            if rwdMap[i] then
                table.insert(list, rwdMap[i])
            end
        end
        -- dump(list, "refreshTableView", 10)
        self.ui:setTableViewDataSource("m_rewardsTableView", list)
    end
    if self.getRwdCancelable then
        self.getRwdCancelable()
    end
    self.getRwdCancelable = XEvtTimer:getMultiReward({alliance_reward, attack_reward, total_reward}, function()
        self.getRwdCancelable = nil
        XEvtTimer:getRewardById(alliance_reward, function(rwdData)
            rwdMap[1] = {
                title = getLang("650258"), -- 650258=联盟奖励
                rwdData = rwdData
            }
            -- doRefresh()
        end)
        XEvtTimer:getRewardById(attack_reward, function(rwdData)
            rwdMap[2] = {
                title = getLang("2910563"), -- 2910563=攻打奖励
                rwdData = rwdData
            }
            -- doRefresh()
        end)
        XEvtTimer:getRewardById(total_reward, function(rwdData)
            rwdMap[3] = {
                title = getLang("2910564"), -- 2910564=击杀奖励
                rwdData = rwdData
            }
        end)
        doRefresh()
    end)
end

function SuperCampRewardView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end


function SuperCampRewardView:onEnter()
end

function SuperCampRewardView:onExit()
    if self.getRwdCancelable then
        self.getRwdCancelable()
    end
end


function SuperCampRewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function SuperCampRewardView:onTouchMoved(x, y)

end

function SuperCampRewardView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    end
end

function SuperCampRewardView:getRewadTimeCount()
    local ins = Drequire("game.Battlefield.SuperCampController").getInstance()
    local lastTimes = ins:getLastAttackTimes()
    local totalTimes = ins:getTotalAttackTImes()
    return lastTimes, totalTimes
end

function SuperCampRewardView:getData()
    local data = {
        alliance_reward = self.m_info.alliance_reward,
        attack_reward = self.m_info.attack_reward,
        total_reward = self.m_info.total_reward
    }
    return data
end

function SuperCampRewardView:getIconNode()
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

return SuperCampRewardView