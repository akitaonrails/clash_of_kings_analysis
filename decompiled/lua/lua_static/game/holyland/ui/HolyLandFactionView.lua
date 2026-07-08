HolyLandFactionView = class("HolyLandFactionView", PopupBaseView)
HolyLandFactionKingdomCell = class("HolyLandFactionKingdomCell", cc.Layer)
HolyLandFactionMemberCell = class("HolyLandFactionMemberCell", cc.Layer)
HolyLandFactionRewardCell = class("HolyLandFactionRewardCell", cc.Layer)

local themes = {
    {bg="Common666_butten_cehngyeqian_zhong.png", color=cc.c4b(0xfb, 0xeb, 0xbb, 0xff)},
    {bg="Common666_butten_lanyeqian_xiao.png", color=cc.c4b(0x8c, 0x93, 0x99, 0xff)}
}

local RewardButtonAction = {
    DISABLED=0,
    GET=1,
    GO=2
}

function HolyLandFactionKingdomCell:create(previewCB)
    local node = HolyLandFactionKingdomCell.new(previewCB)
	Drequire("game.holyland.ui.HolyLandFactionKingdomCell_ui"):create(node, 1)
    return node
end

function HolyLandFactionKingdomCell:ctor(previewCB)
    self.previewCB = previewCB
end

function HolyLandFactionKingdomCell:onEnter()
    gNotifierCenter:listen("sanctuaryCross.setIcon", self.onSetCampIconSuccess, self)
end

function HolyLandFactionKingdomCell:onExit()
    gNotifierCenter:ignore("sanctuaryCross.setIcon", self.onSetCampIconSuccess, self)
end

function HolyLandFactionKingdomCell:onRewardBtnClicked()
    if self.previewCB then
        self.previewCB()
    end
end

function HolyLandFactionKingdomCell:onSetCampIconSuccess(data)
    if self.camp == HolyLandController:getInstance():getLordData().user.camp then
        self.ui.m_pKingdomIcon:setSpriteFrame(string.format("paihangbang_qizhi%s.png", data.icon))
    end
end

function HolyLandFactionKingdomCell:updateCell(rank, data)
    self.ui.m_pKingdomRankingLabel:setString(tostring(rank))
    self.ui.m_pKingdomNameLabel:setString(data.name)
    self.ui.m_pKingdomPower:setString(CC_CMDITOA(data.score))
    local icon = data.icon == "icon" and 1 or data.icon
    self.ui.m_pKingdomIcon:setSpriteFrame(string.format("paihangbang_qizhi%s.png", data.icon))
    self.camp = data.campId

    local lordData = HolyLandController:getInstance():getLordData().user
    if data.campId == lordData.camp then
        self.ui.m_pKingdomNameLabel:setColor(cc.c3b(0x2b, 0xef, 0x0a))
    end
end

-------------------------------------------------------------------------------------------------

function HolyLandFactionMemberCell:create()
    local node = HolyLandFactionMemberCell.new()
	Drequire("game.holyland.ui.HolyLandFactionMemberCell_ui"):create(node, 1)
    return node
end

function HolyLandFactionMemberCell:updateCell(data)
    self.ui.m_pMemberName:setString(data.name)
    self.ui.m_pMemberPower:setString(CC_CMDITOA(data.power))
    self.ui.m_pMemberIcon:setSpriteFrame(data.pic..".png")

    if data.uid == PlayerInfoController:getUid() then
        self.ui.m_pMemberName:setColor(cc.c3b(0x2b, 0xef, 0x0a))
    end
end

-------------------------------------------------------------------------------------------------

function HolyLandFactionRewardCell:create(btnCB)
    local node = HolyLandFactionRewardCell.new(btnCB)
	Drequire("game.holyland.ui.HolyLandFactionRewardCell_ui"):create(node, 1)
    node:initNode()
    return node
end

function HolyLandFactionRewardCell:initNode()
    self:createTableView()
end

function HolyLandFactionRewardCell:onEnter()
    gNotifierCenter:listen("sanctuary_rank.campReward", self.onGetRewardSuccess, self)
    registerScriptObserver(self, self.refreshReward, MSG_GET_REWARD_DETAIL_BACK)
end

function HolyLandFactionRewardCell:onExit()
    gNotifierCenter:ignore("sanctuary_rank.campReward", self.onGetRewardSuccess, self)
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function HolyLandFactionRewardCell:ctor(btnCB)
    self.btnCB = btnCB
end

function HolyLandFactionRewardCell:refreshReward(ref)
    if ref:getCString() == self.rewardId then
        self:realRefreshReward()
    end
end

function HolyLandFactionRewardCell:realRefreshReward()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    self.rewardData = arrayToLuaTable(reward)
    self.tableView:reloadData()
end

function HolyLandFactionRewardCell:createTableView()
    local tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
    self.ui.m_pNodeList:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()

    self.tableView = tableView
end

function HolyLandFactionRewardCell:cellSizeForTable(tab, idx)
    return 70, 60
end

function HolyLandFactionRewardCell:cellAtIndex(tab, idx)
    idx = idx + 1
    local info = self.rewardData[idx]
    local cell = cc.Layer:create()
    Drequire("game.chapter.ChapterRewardCell_ui"):create(cell)
    LibaoCommonFunc.createRewardItemInfo(info, cell.ui.m_picNode, 96, nil, nil, nil, true)
    cell.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
    cell:setScale(0.55)
    return cell
end

function HolyLandFactionRewardCell:numberOfCellsInTableView(tab, idx)
    if self.rewardData then
        return #self.rewardData
    end
    return 0
end

function HolyLandFactionRewardCell:updateCell(index, currScore, currCityNum, rewardConfig, alreadyGet)
    local reward = GlobalData:call("getCachedRewardData", rewardConfig.reward)
    self.rewardId = rewardConfig.reward
    self.rewardConfigId = rewardConfig.id
    if not reward then
        GlobalData:call("requestRewardData", rewardConfig.reward)
    else
        self:realRefreshReward()
    end
    local format1 = "<s 20><c ffffffff>"
    local format2 = "<c 44b662ff>"
    local scoreDesc = string.format("%s%d/%d%s", format2, currScore, rewardConfig.score, format1)
    local cityDesc = string.format("%s%d/%d%s", format2, currCityNum, rewardConfig.city_num, format1)
    local tip = getLang(rewardConfig.dialog, scoreDesc, cityDesc)
    tip = string.format("%s%d.%s", format1, index, tip)
    self.ui.m_pInfoLabel:removeAllChildren()

    local label = IFHyperlinkText:call("create", tip,cc.size(470, 0), false, false)
    label:setAnchorPoint(0, 0.5)
    self.ui.m_pInfoLabel:addChild(label)

    if alreadyGet then  -- 已领取
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_pGetRewardBtn, getLang("52630793"))    -- 已领取
        self.ui.m_pBtnLabel:setString(getLang("52630793"))
        self.ui.m_pGetRewardBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_lv_xiao2.png"), CCControlStateNormal)
        self.ui.m_pGetRewardBtn:setEnabled(false)
        self.btnAction = RewardButtonAction.DISABLED
    elseif (currScore >= rewardConfig.score) and (currCityNum >= rewardConfig.city_num) then    -- 已达成, 未领取
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_pGetRewardBtn, getLang("52630794"))    -- 领取
        self.ui.m_pBtnLabel:setString(getLang("52630794"))
        -- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pGetRewardBtn, "Common666_butten_cheng_xiao2.png")
        self.ui.m_pGetRewardBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_cheng_xiao2.png"), CCControlStateNormal)
        self.ui.m_pGetRewardBtn:setEnabled(true)
        self.btnAction = RewardButtonAction.GET
    else    -- 未达成
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_pGetRewardBtn, getLang("106228"))      -- 前往
        self.ui.m_pBtnLabel:setString(getLang("106228"))
        self.ui.m_pGetRewardBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_lv_xiao2.png"), CCControlStateNormal)
        self.ui.m_pGetRewardBtn:setEnabled(true)
        self.btnAction = RewardButtonAction.GO
    end
end

function HolyLandFactionRewardCell:onGetRewardSuccess(data)
    if data.rewardId == self.rewardId and data.success then
        self.ui.m_pBtnLabel:setString(getLang("52630793"))    -- 已领取
        self.ui.m_pGetRewardBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Common666_butten_lv_xiao2.png"), CCControlStateNormal)
        self.ui.m_pGetRewardBtn:setEnabled(false)
        self.btnAction = RewardButtonAction.DISABLED
    end
end

function HolyLandFactionRewardCell:onRequireGetReward()
    if self.btnCB then
        self.btnCB(self.rewardId, self.rewardConfigId, self.btnAction)
    end
end

------------------------------------------------------------------------------------------

function HolyLandFactionView:create(page)
    local node = HolyLandFactionView.new()
    Drequire("game.holyland.ui.HolyLandFactionView_ui"):create(node, 0)
    node:initNode(page)
    return node
end

function HolyLandFactionView:initNode(page)
    self.ui.m_labelTitle:setString(getLang("382087"))           -- 阵营
    self.ui.m_pPowerRankingLabel:setString(getLang("382088"))   -- 势力排名
    self.ui.m_pMembersLabel:setString(getLang("382089"))        -- 我的阵营
    self.ui.m_pRewardsLabel:setString(getLang("382090"))        -- 势力奖励

    self.ui.m_pKingdomRankLabel:setString(getLang("170008"))    -- 排名
    self.ui.m_pKingdomNameLabel:setString(getLang("140247"))    -- 领主名称
    self.ui.m_pKingdomPointLabel:setString(getLang("52248160")) -- 势力值
    self.ui.m_pKingdomRewardsLabel:setString(getLang("102139")) -- 奖励

    self.ui.m_pMembersKingdomNameLabel:setString(getLang("140247"))     -- 领主名称
    self.ui.m_pMembersKingdomPointLabel:setString(getLang("53107921"))  -- 部队战力
    self.ui.m_pOfficialLabel:setString(getLang("110026"))               -- 官员

    self.campRankList = {}

    self.campUserList = {}
    self.kingIndex = -1
    self.officialIndex = -1
    self.normalMemberIndex = -1

    self.campIcon = 1

    -- self:readRewardConfig()
    self:readRankRewardConfig()

    self:createKingdomTableView()
    self:createMembersTableView()
    self:createEightMemberNodes()
    -- self:createRewardsTableView()

    page = page or 0

    if page == 0 then
        self:onSelectMembers()
    else
        self:onSelectPowerRanking()
    end
end

function HolyLandFactionView:readRewardConfig()
    self.rewardConfig = {}
    local xmlData = luaXmlController:getGroupByKey("san_camp_score_reward")
    for k,v in pairs(xmlData) do
        table.insert(self.rewardConfig, {score=tonumber(v.score), city_num=tonumber(v.city_num), reward=v.reward, id=v.id, dialog=v.dialog})
    end
    table.sort(self.rewardConfig, function(a, b)
        return a.score < b.score
    end)
end

function HolyLandFactionView:readRankRewardConfig()
    self.rankRewardConfig = {}
    local xmlData = luaXmlController:getGroupByKey("san_camp_rank_reward")
    for k,v in pairs(xmlData) do
        local range = string.split(v.rank, "-")
        table.insert(self.rankRewardConfig, {id=v.id, reward=v.reward, first=tonumber(range[1]), last=tonumber(range[2])})

        local reward = GlobalData:call("getCachedRewardData", v.reward)
        if not reward then
            GlobalData:call("requestRewardData", v.reward)
        end
    end
    table.sort(self.rankRewardConfig, function(a,b)
        return a.first < b.first
    end)
end

function HolyLandFactionView:onEnter()
    gNotifierCenter:listen("sanctuary_rank.getCampDataView", self.onGetCampMemberData, self)
    gNotifierCenter:listen("sanctuary_rank.getAllCampDataView", self.onGetCampRank, self)
    gNotifierCenter:listen("sanctuary_rank.getCampRewardView", self.onGetCampRewardData, self)
    gNotifierCenter:listen("sanctuary_rank.campReward", self.onGetRewardSuccess, self)
    gNotifierCenter:listen("sanctuaryCross.setIcon", self.onSetCampIconSuccess, self)

    HolyLandController:getInstance():getCmdManager():requsetCampRank()
    HolyLandController:getInstance():getCmdManager():requestCampMemberData()
    LuaScriptGuideController:getInstance():addUI("SanBattle_Camp_Close", self.ui.m_btnBack)

    registerScriptObserver(self, self.onGuideShowMember, "Msg_SanBattle_Member_Show")
    registerScriptObserver(self, self.onGuideHideMember, "Msg_SanBattle_Member_Hide")
     
    registerScriptObserver(self, self.onGuideShowLeader, "Msg_SanBattle_Leader_Show")
    registerScriptObserver(self, self.onGuideHideLeader, "Msg_SanBattle_Leader_Hide")

    -- HolyLandController:getInstance():getCmdManager():requestCampRewardData()
end

function HolyLandFactionView:onExit()
    gNotifierCenter:ignore("sanctuary_rank.getCampDataView", self.onGetCampMemberData, self)
    gNotifierCenter:ignore("sanctuary_rank.getAllCampDataView", self.onGetCampRank, self)
    gNotifierCenter:ignore("sanctuary_rank.getCampRewardView", self.onGetCampRewardData, self)
    gNotifierCenter:ignore("sanctuary_rank.campReward", self.onGetRewardSuccess, self)
    gNotifierCenter:ignore("sanctuaryCross.setIcon", self.onSetCampIconSuccess, self)

    unregisterScriptObserver(self, "Msg_SanBattle_Member_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_Member_Hide")
    unregisterScriptObserver(self, "Msg_SanBattle_Leader_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_Leader_Hide")
end

function HolyLandFactionView:onGuideShowLeader()
    self.ui.m_guideLeader:setVisible(true)
    self.m_leaderAct = HolyLandController:getInstance():startBreathEffect(self.ui.m_guideLeader)
end

function HolyLandFactionView:onGuideHideLeader()
    self.ui.m_guideLeader:setVisible(false)
    if self.m_leaderAct then
        self.ui.m_guideLeader:stopAction(self.m_leaderAct)
    end
    
end


function HolyLandFactionView:onGuideShowMember()
    self.ui.m_guideLord:setVisible(true)
    self.ui.m_guideOfficial:setVisible(true)
    self.m_lordAct = HolyLandController:getInstance():startBreathEffect(self.ui.m_guideLord)
    self.m_lordOfficial = HolyLandController:getInstance():startBreathEffect(self.ui.m_guideOfficial)
end

function HolyLandFactionView:onGuideHideMember()
    self.ui.m_guideLord:setVisible(false)
    self.ui.m_guideOfficial:setVisible(false)
    if self.m_lordAct then
         self.ui.m_guideLord:stopAction(self.m_lordAct)
    end
    if self.m_lordOfficial then
         self.ui.m_guideOfficial:stopAction(self.m_lordOfficial)
    end
   
end

function HolyLandFactionView:onGetCampRank(data)
    if #data.campList == 0 then
        return
    end
    
    local lordData = HolyLandController:getInstance():getLordData().user
    self.campRankList = data.campList
    local count = math.min(3, #data.campList)
    for i=1,count do
        local icon = data.campList[i].icon == "icon" and 1 or tonumber(data.campList[i].icon)
        self.ui["m_pRankingKingdomIcon"..i]:setSpriteFrame(string.format("paihangbang_qizhi%d.png", icon))
        self.ui["m_pRankingKingdomName"..i]:setString(string.format("%d#%s", data.campList[i].campId, data.campList[i].name))
        self.ui["m_pRankingKingdomPoint"..i]:setString(tostring(data.campList[i].score))
        if data.campList[i].campId == lordData.camp then
            self.selfCampIcon = self.ui["m_pRankingKingdomIcon"..i]
            self.ui["m_pRankingKingdomName"..i]:setColor(cc.c3b(0x2b, 0xef, 0x0a))
        end
    end

    for k,v in pairs(data.campList) do
        if v.campId == lordData.camp then
            if v.icon == "icon" then
                self.campIcon = 1
            else
                self.campIcon = tonumber(v.icon)
            end
            break
        end
    end
    self.kingdomTableView:reloadData()
end

function HolyLandFactionView:onGetCampMemberData(data)
    self.campUserList = data.campUserList
    table.sort(self.campUserList, function(a, b)
        return a.position < b.position
    end)
    if #self.campUserList > 0 and self.campUserList[1].position == 0 then
        self.kingIndex = 1
    end

    if #self.campUserList > 1 and self.campUserList[2].position <=8 then
        self.officialIndex = 2
    end

    for i=3,#self.campUserList do
        if self.campUserList[i].position > 8 then
            self.normalMemberIndex = i
            break
        end
    end

    self:refreshKing()
    self:refreshEightOfficials()
    self.memberTableView:reloadData()
end

function HolyLandFactionView:onGetCampRewardData(data)
    print("onGetCampRewardData")
    self.rewardData = data
    self.rewardsTableView:reloadData()
end

function HolyLandFactionView:isRewardAlreadyGet(rewardConfigId)
    if self.rewardData then
        for k,v in pairs(self.rewardData.rewardArray) do
            if v == rewardConfigId then
                return true
            end
        end
    end
    return false
end

function HolyLandFactionView:onGetRewardSuccess(data)
    if data.success then
        local reward = GlobalData:call("getCachedRewardData", data.rewardId)
        PortActController:call("flyReward", reward, showBg)
        table.insert(self.rewardData.rewardArray, data.rewardConfigId)
    end
end

function HolyLandFactionView:onSetCampIconSuccess(data)
    if self.selfCampIcon then
        self.selfCampIcon:setSpriteFrame(string.format("paihangbang_qizhi%s.png", data.icon))
    end
    self.campIcon = tonumber(data.icon)
end

function HolyLandFactionView:createKingdomTableView()
    local size = cc.Director:getInstance():getVisibleSize()
    local ws = self.ui.m_pKingdomBottomNode:convertToWorldSpace(ccp(0,0))
    local top = ws.y-55
    local bottom = 0
    local posY = (top+bottom)/2
    local ns = self.ui.m_pPowerRankingNode:convertToNodeSpace(ccp(0, posY))
    self.ui.m_pKingdomScrollAreaNode:setContentSize(cc.size(size.width,top-bottom))
    self.ui.m_pKingdomScrollAreaNode:setPositionY(ns.y)

    local tableView = cc.TableView:create(cc.size(size.width,top-bottom))
    self.ui.m_pKingdomScrollAreaNode:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:kingdomCellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:kingdomCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInKingdomTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.kingdomTableView = tableView
end

function HolyLandFactionView:kingdomCellSizeForTable(tab, idx)
    return 640,120
end

function HolyLandFactionView:kingdomCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = HolyLandFactionKingdomCell:create(function()
            self:rankRewardPreview()
        end)
    end
    cell:updateCell(idx + 4, self.campRankList[idx + 4])
    return cell
end

function HolyLandFactionView:numberOfCellsInKingdomTableView(tab, idx)
    if #self.campRankList <= 3 then
        return 0
    end
    return #self.campRankList - 3
end

function HolyLandFactionView:createEightMemberNodes()
    local xSpan = 166
    local ySpan = 150
    local xAdjust = 70
    local yAdjust = 100
    local tag = 0
    for i=1,0,-1 do
        for j=0,3 do
            local node = Drequire("game.holyland.ui.HolyLandFactionKingdomNode"):create()
            node:setTag(tag)
            tag = tag + 1
            node:setVisible(false)
            node:setPosition(xSpan * j + xAdjust, ySpan * i + yAdjust)
            self.ui.m_pEightMemberNode:addChild(node)
        end
    end
end

function HolyLandFactionView:refreshKing()
    if self.kingIndex ~= -1 then
        self.ui.m_pKingIcon:setSpriteFrame(self.campUserList[self.kingIndex].pic..".png")
        self.ui.m_pKingNameLabel:setString(tostring(self.campUserList[self.kingIndex].name))
        self.ui.m_pKingPowerLabel:setString(CC_CMDITOA(self.campUserList[self.kingIndex].power))
        if self.campUserList[self.kingIndex].uid == PlayerInfoController:getUid() then
            self.ui.m_pKingNameLabel:setColor(cc.c3b(0x2b, 0xef, 0x0a))
        end
    end
end

function HolyLandFactionView:refreshEightOfficials()
    if self.officialIndex ~= -1 then
        local maxIndex = self.normalMemberIndex == -1 and #self.campUserList or self.normalMemberIndex-1
        for k=self.officialIndex,maxIndex do
            local node = self.ui.m_pEightMemberNode:getChildByTag(k-self.officialIndex)
            if not node then
                print("official number is greater than 8")
                return
            end
            node:setVisible(true)
            node:setData(self.campUserList[k])
        end
    end
end

function HolyLandFactionView:createMembersTableView()
    local size = cc.Director:getInstance():getVisibleSize()
    local ws = self.ui.m_pMemberBottomNode:convertToWorldSpace(ccp(0,0))
    local top = ws.y-40
    local bottom = 0
    local posY = (top+bottom)/2
    local ns = self.ui.m_pMembersNode:convertToNodeSpace(ccp(0, posY))
    self.ui.m_pMembersScrollAreaNode:setContentSize(cc.size(size.width,top-bottom))
    self.ui.m_pMembersScrollAreaNode:setPositionY(ns.y)

    local tableView = cc.TableView:create(cc.size(size.width,top-bottom))
    self.ui.m_pMembersScrollAreaNode:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:membersCellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:memberCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInMembersTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.memberTableView = tableView
end

function HolyLandFactionView:membersCellSizeForTable(tab, idx)
    return 640,140
end

function HolyLandFactionView:memberCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = HolyLandFactionMemberCell:create()
    end
    cell:updateCell(self.campUserList[self.normalMemberIndex+idx])
    return cell
end

function HolyLandFactionView:numberOfCellsInMembersTableView(tab, idx)
    if self.normalMemberIndex ~= -1 then
        return #self.campUserList - self.normalMemberIndex + 1
    end
    return 0
end


function HolyLandFactionView:createRewardsTableView()
    local size = cc.Director:getInstance():getVisibleSize()
    local ws = self.ui.m_pTitleNode:convertToWorldSpace(ccp(0, 0))
    local top = ws.y - 110
    local bottom = 0
    local pos = self.ui.m_pRewardNode:convertToNodeSpace(ccp(0, (top+bottom)/2))
    self.ui.m_pRewardTableViewNode:setPositionY(pos.y)
    self.ui.m_pRewardTableViewNode:setContentSize(cc.size(size.width, top-bottom))

    local tableView = cc.TableView:create(self.ui.m_pRewardTableViewNode:getContentSize())
    self.ui.m_pRewardTableViewNode:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:rewardsCellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:rewardsCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInRewardsTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()
    self.rewardsTableView = tableView
end

function HolyLandFactionView:rewardsCellSizeForTable(tab, idx)
    return 640,130
end

function HolyLandFactionView:rewardsCellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = HolyLandFactionRewardCell:create(function(rewardId, rewardConfigId, action)
            if action == RewardButtonAction.GET then
                self:getReward(rewardId, rewardConfigId)
            elseif action == RewardButtonAction.GO then
                self:backToMap()
            else
                print("do nothing", action)
            end
        end)
    end
    local score = self.rewardData and self.rewardData.score or 0
    local nodeNum = self.rewardData and self.rewardData.nodeNum or 0
    cell:updateCell(idx, score, nodeNum, self.rewardConfig[idx], self:isRewardAlreadyGet(self.rewardConfig[idx].id))
    return cell
end

function HolyLandFactionView:numberOfCellsInRewardsTableView(tab, idx)
    return #self.rewardConfig
end

function HolyLandFactionView:onChangeFlagClicked()
    local selectFlagView = Drequire("game.holyland.ui.HolyLandSelectFlag"):create(self.campIcon, function(selectedId)
        print("HolyLandFactionView:onChangeFlagClicked", selectedId)
        if selectedId ~= -1 then
            HolyLandController:getInstance():getCmdManager():setCampIcon(tostring(selectedId))
        end
    end)
    PopupViewController:addPopupView(selectFlagView)
end

-- 获取阵营进度奖励
function HolyLandFactionView:getReward(taskId, rewardConfigId)
    HolyLandController:getInstance():getCmdManager():getCampReward(taskId, rewardConfigId)
end

-- 回到大地图
function HolyLandFactionView:backToMap()
    HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(HolyLandController:getInstance():getLordData().user.nodeId, 0.9, 0.5)
    self:closeSelf()
end

function HolyLandFactionView:onClickBtnBack()
    self:closeSelf()
end

function HolyLandFactionView:onSelectPowerRanking()
    -- if table.isNilOrEmpty(self.campRankList) then
    --     LuaController:flyHint("", "", getLang("53107930"))   -- 请在战斗阶段开始后查看
    --     return
    -- end
    self.ui.m_pPowerRankingNode:setVisible(true)
    self.ui.m_pMembersNode:setVisible(false)
    self.ui.m_pRewardNode:setVisible(false)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pPowerRankingBtn, themes[1].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pMembersBtn, themes[2].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pRewardsBtn, themes[2].bg)

    self.ui.m_pPowerRankingLabel:setTextColor(themes[1].color)
    self.ui.m_pMembersLabel:setTextColor(themes[2].color)
    self.ui.m_pRewardsLabel:setTextColor(themes[2].color)
end

function HolyLandFactionView:onSelectMembers()
    self.ui.m_pPowerRankingNode:setVisible(false)
    self.ui.m_pMembersNode:setVisible(true)
    self.ui.m_pRewardNode:setVisible(false)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pPowerRankingBtn, themes[2].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pMembersBtn, themes[1].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pRewardsBtn, themes[2].bg)

    self.ui.m_pPowerRankingLabel:setTextColor(themes[2].color)
    self.ui.m_pMembersLabel:setTextColor(themes[1].color)
    self.ui.m_pRewardsLabel:setTextColor(themes[2].color)
end

function HolyLandFactionView:onSelectRewards()
    self.ui.m_pPowerRankingNode:setVisible(false)
    self.ui.m_pMembersNode:setVisible(false)
    self.ui.m_pRewardNode:setVisible(true)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pPowerRankingBtn, themes[2].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pMembersBtn, themes[2].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pRewardsBtn, themes[1].bg)

    self.ui.m_pPowerRankingLabel:setTextColor(themes[2].color)
    self.ui.m_pMembersLabel:setTextColor(themes[2].color)
    self.ui.m_pRewardsLabel:setTextColor(themes[1].color)
end

function HolyLandFactionView:onRankingOneRewardBtnClicked()
    self:rankRewardPreview()
end

function HolyLandFactionView:onRankingTwoRewardBtnClicked()
    self:rankRewardPreview()
end

function HolyLandFactionView:onRankingThreeRewardBtnClicked()
    self:rankRewardPreview()
end

function HolyLandFactionView:rankRewardPreview()
    local view = Drequire("game.holyland.ui.HolyLandRankRewardPreview").new(self.rankRewardConfig)
    PopupViewController:addPopupView(view)
end

return HolyLandFactionView