---
--- Created by pengzhou.
--- DateTime: 2018/4/25 上午11:48
---

local AllServerRankView = class("AllServerRankView",
 function()
        return PopupBaseView:create()
    end)

function AllServerRankView:create()
    local view = AllServerRankView.new()
    Drequire("game.activity.AllServerRank.AllServerRankView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function AllServerRankView:initView()

    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")

    local xmlData = CCCommonUtilsForLua:getGroupByKey("k_star")
    self.m_data = {}

    if xmlData then
        for k,v in pairs(xmlData) do
            if v.title and v.title ~= "" and v.location and v.show == "1" then

                v.rankType = self:getRankTypeByXml(v.type)

                if not self.m_data[v.location] then
                    self.m_data[v.location] = {}
                end

                if not v.rank then -- 排序字段
                    v.rank = 1
                end

                if v.rankType then
                    table.insert(self.m_data[v.location],v)
                end
            end
        end
    end

    for i, v in pairs(self.m_data) do
        table.sort(v, function ( data1, data2 )
            return tonumber(data1.rank) < tonumber(data2.rank)
        end)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabButton1, getLang("4511018")) -- 4511018=上期总榜单
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabButton2, getLang("4511019")) --  4511019=累积总榜单
    self.ui.m_desLabel:setString(getLang("4511034")) -- 4511034=排行榜上的领主都是全服万人敬仰的霸主，闻名世界！

    self:initNodeEvent()
    self:initTouchLayer()

    local resName = "wangguan_1"
    local particle = ParticleController:call("createParticle", resName)
    particle:setPosition(cc.p(80,50))
    self.ui.m_pWangGuan:addChild(particle)

    return true
end


function AllServerRankView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function AllServerRankView:onEnter()
    self:setTitleName(getLang("4511017")) -- 4511017=名人录
    self.ui.m_pTableView:setTouchEnabled(true)

    if self.m_tab then
        self:setTab(tonumber(self.m_tab))
    else
        self:setTab(2)
    end
end

function AllServerRankView:onExit()
    self.ui.m_pTableView:setTouchEnabled(false)
end

function AllServerRankView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end


function AllServerRankView:setTab(idx)
    self.ui.m_tabButton1:setEnabled( not (1 == idx) )
    self.ui.m_tabButton2:setEnabled( not (2 == idx) )

    self.m_tab = tostring(idx)
    self.ui:setTableViewDataSource("m_pTableView", self.m_data[tostring(idx)])
end

function AllServerRankView:onTabButton1Click(pSender, event)
    self:setTab(1)
end

function AllServerRankView:onTabButton2Click(pSender, event)
    self:setTab(2)
end


function AllServerRankView:getRankTypeByXml(type)

    if not self.m_xmlToRankType then
        self.m_xmlToRankType = {
            [1] = AllServerRankType.KILL_RAISE,  -- 上期杀敌榜
            [2] = AllServerRankType.PLAY_POWER_RAISE,  -- 上期战力提升榜
            [3] = AllServerRankType.AVATAR_SUM_EXP_RAISE,  -- 上期图鉴点数提升榜
            [4] = AllServerRankType.LORD_POWER_RAISE, -- 上期领主角色战力提升榜
            [5] = AllServerRankType.TRAIN_POWER_RAISE, -- 上期领主训练部队战力榜
            [6] = AllServerRankType.ATTACK_WIN_RAISE, -- 上期领主进攻胜利次数榜
            [7] = AllServerRankType.DEFEND_WIN_RAISE, -- 上期领主防御胜利次数榜
            [8] = nil,
            [9] = nil,
            [10] = nil,
            [11] = AllServerRankType.KILL, -- 全服杀敌榜
            [12] = AllServerRankType.PLAY_POWER, -- 全服战力榜
            [13] = AllServerRankType.AVATAR_SUM_EXP, -- 全服图鉴点数榜
            [14] = AllServerRankType.LORD_POWER, -- 全服领主角色战力榜
            [15] = AllServerRankType.TRAIN_POWER, -- 全服领主训练部队战力榜
            [16] = AllServerRankType.ATTACK_WIN, -- 全服领主进攻胜利次数榜
            [17] = AllServerRankType.DEFEND_WIN, -- 全服领主防御胜利次数榜
            [18] = nil,
            [19] = nil,
            [20] = nil,
        }
    end

    return self.m_xmlToRankType[tonumber(type)]
end


function AllServerRankView:onTouchBegan(x, y)
    --Dprint("@@ ActivityArmamentGameView:onTouchBegan")

    if not self.ui.m_pTableView:isTouchMoved() and  isTouchInside(self.ui.m_listNode, x, y) then
        local data = self.m_data[self.m_tab]
        if data then
            for k,v in ipairs(data) do

                local cell = self.ui.m_pTableView:cellAtIndex(k - 1)
                if cell and cell:isTouched(x,y) then
                    return true
                end
            end
        end
    end

    return false
end

function AllServerRankView:onTouchMoved(x, y)

end

function AllServerRankView:onTouchEnded(x, y)

    if not self.ui.m_pTableView:isTouchMoved() and  isTouchInside(self.ui.m_listNode, x, y) then
        local data = self.m_data[self.m_tab]
        if data then
            for k,v in ipairs(data) do
                local cell = self.ui.m_pTableView:cellAtIndex(k - 1)
                if cell and cell:isTouched(x,y) then

                    local detailView = Drequire("game.activity.AllServerRank.AllServerRankDetailView"):create(cell.m_info)
                    if detailView then
                        PopupViewController:addPopupInView(detailView)
                    end
                end

            end
        end
    end
    
end

return AllServerRankView