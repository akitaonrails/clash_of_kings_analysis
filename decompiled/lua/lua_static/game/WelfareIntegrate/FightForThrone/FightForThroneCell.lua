local FightForThroneCell = class("FightForThroneCell", cc.TableViewCell)

function FightForThroneCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FightForThroneCell.ccbi",0,nil,true,{})
    self:initCell()
end

function FightForThroneCell:initCell()
end

function FightForThroneCell:refreshCell( info, idx )
    self.m_data = info
    local showType = info.showType
    local subType = info.subType
    self.ui.m_node1:setVisible(showType == 1)
    self.ui.m_node2:setVisible(showType == 2)
    self.ui.m_node3:setVisible(showType == 3)

    if showType == 1 then
        local title = subType == 1 and getLang("52793394") or getLang("52793397")
        self.ui.m_lbTitle:setString(title)
        self:setUI(self.ui.m_allianceIcon1)
    elseif showType == 2 then
        self.ui.m_bg2_1:setVisible(subType == 3)
        self.ui.m_lbTitle2:setVisible(subType == 3)
        self.ui.m_lbTitle2:setString(getLang("52793398"))
        self.ui.m_line:setVisible(not info.hideLine)
        self.ui.m_bg2_3:setVisible(info.hideLine)
        self.ui.m_bg2_2:setVisible(not info.hideLine)

        local showRankSpr = atoi(info.rank) <= 3
        self.ui.m_rankSpr:setVisible(showRankSpr)
        self.ui.m_lbRankNum:setVisible(not showRankSpr)
        if showRankSpr then
            local pic = "Common666_hanshuang_icon_paiming"..info.rank..".png"
            local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic)
            if frame then
                self.ui.m_rankSpr:setSpriteFrame(frame)
            end
        end
        self.ui.m_lbRankNum:setString(info.rank)

        self:setUI(self.ui.m_allianceIcon2)
    elseif showType == 3 then
        self.ui.m_lbPointTxt:setString(getLang("52793405", info.point))
        self.ui.m_bgLight:setVisible(info.isLight==true)
        self.rewardId = info.rewardId
        self:checkRewardId()
    end
end

function FightForThroneCell:setUI(allianceIconNode)
    local info = self.m_data
    if allianceIconNode then
        allianceIconNode:removeAllChildren()
        local icon = info.icon
        if not icon then icon = "Allance_flay" end
        local flag = AllianceFlagPar:call("create", icon..".png")
        flag:setScale(0.4)
        allianceIconNode:addChild(flag)
    end

    local showType = info.showType
    local lbAbbr = self.ui["m_lbAbbr"..showType]
    local lbName = self.ui["m_lbName"..showType]
    local bTimeTxt1 = self.ui["m_lbTimeTxt"..showType.."_1"]
    local bTimeTxt2 = self.ui["m_lbTimeTxt"..showType.."_2"]
    local lbTime1 = self.ui["m_lbTime"..showType.."_1"]
    local lbTime2 = self.ui["m_lbTime"..showType.."_2"]
    lbAbbr:setString("")
    if showType == 1 then
        local noCurOccupy = string.isNilOrEmpty(info.uuid)
        self.ui["m_content"..showType]:setVisible(not noCurOccupy)
        if noCurOccupy then
            self.ui["m_lbTip"..showType]:setString(getLang("52793458"))
        end
        self.ui["m_lbTip"..showType]:setVisible(noCurOccupy)
    end
    local abbrStr = string.isNilOrEmpty(info.abbr) and "" or string.format("(%s)",info.abbr)
    local nameStr = abbrStr..info.playerName
    lbName:setString(nameStr)
    bTimeTxt1:setString(getLang("52793426"))
    self.ui["m_lbTime"..showType.."_1"]:setString(format_time(info.totalHoldSeconds))
    if showType==1 then
        if info.subType==1 then
            bTimeTxt2:setString(getLang("52793427"))
            lbTime2:setString(format_time(info.continuousHoldSeconds))
        end
        bTimeTxt2:setVisible(info.subType==1)
        lbTime2:setVisible(info.subType==1)
        local namePosY = info.subType==1 and 93 or 83
        lbName:setPositionY(namePosY)
        local txt1PosY = info.subType==1 and 63 or 43
        bTimeTxt1:setPositionY(txt1PosY)
        self.ui["m_lbTime"..showType.."_1"]:setPositionY(txt1PosY)
    end
    local lbWidth = lbAbbr:getContentSize().width
    local namePosX = lbAbbr:getPositionX() + lbWidth + 5
    lbName:setPositionX(namePosX)
    local lbTime1Width = bTimeTxt1:getContentSize().width
    local namePosX = bTimeTxt1:getPositionX() + lbTime1Width + 5
    lbTime1:setPositionX(namePosX)
    local lbTime2Width = bTimeTxt2:getContentSize().width
    local namePosX = bTimeTxt2:getPositionX() + lbTime2Width + 5
    lbTime2:setPositionX(namePosX)
end

function FightForThroneCell:checkRewardId()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function FightForThroneCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_rewardNode:removeAllChildren()
    local width = self.ui.m_rewardNode:getContentSize().width
    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    94,100,0.85,{cc.c3b(255, 255, 255),16},2})
    self.ui.m_rewardNode:addChild(tn)
end

return FightForThroneCell