local ThroneInfoCell = class("ThroneInfoCell", cc.TableViewCell)

function ThroneInfoCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ThroneInfoCell.ccbi",0,nil,true,nil)
    self:initCell()
end

function ThroneInfoCell:initCell()
end

-- state: 0未达到领取条件 1可领奖 2已领取
function ThroneInfoCell:refreshCell(info, idx)
    self.m_data = info
    for index = 1, 4 do
        self.ui["m_node" .. index]:setVisible(info.showType == index)
    end
    local subType = info.subType or 0
    if info.showType == 1 then
        local title = subType == 1 and getLang("52793394") or getLang("52793397")
        self.ui.m_lbTitle:setString(title)
        self:setUI(self.ui.m_allianceIcon1)
    elseif info.showType == 2 then
        self.ui.m_bg2_1:setVisible(subType == 3)
        self.ui.m_lbTitle2:setVisible(subType == 3)
        self.ui.m_lbTitle2:setString(getLang("52793398"))
        self.ui.m_line:setVisible(not info.hideLine)
        self.ui.m_bg2_3:setVisible(subType == 3)
        self.ui.m_bg2_4:setVisible(subType == 4)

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
    elseif info.showType == 3 then
        self:refreshFightRecord(info)
    elseif info.showType == 4 then
        self:refreshKingRecord(info, idx)
    end
end

function ThroneInfoCell:refreshFightRecord(info)
    local _time = atoi(info.time)/1000
    local _type = info.type --0 攻击 1 防御 2 增援 3 到达 4 修理
    local buildingState = info.buildingState or 0 -- 0破损1修理中2完成
    local ownerName = info.ownerName or "" -- 修理玩家名
    local attacker = info.att or {}
    local defender = info.def or {}
    local defenderUid = defender and defender.uid or ""
    local defenderName = defender and defender.name or ""
    local defenderAbbr = defender and defender.abbr or ""
    local defenderAllianceUid = defender and defender.allianceId or ""
    local attackerUid = attacker and attacker.uid or ""
    local attackerName = attacker and attacker.name or ""
    local attackerAbbr = attacker and attacker.abbr or ""
    local attackerAllianceUid = attacker and attacker.allianceId or ""
    local defenderNameStr = ""
    local attackerNameStr = ""
    if defender then
        if defenderAbbr ~= "" then
            defenderNameStr = "(" .. defenderAbbr .. ")" .. defenderName
        else
            defenderNameStr = defenderName
        end
    end
    if attacker then
        if attackerAbbr ~= "" then
            attackerNameStr = "(" .. attackerAbbr .. ")" .. attackerName
        else
            attackerNameStr = attackerName
        end
    end

    local infoColor = 2
    local contentStr = ""
    local buildingName = ""
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local usrName = playerInfo:getProperty("name")
    local selfAllianceUid = ""
    if playerInfo and playerInfo:call("isInAlliance") then
        selfAllianceUid = playerInfo:call("getAllianceId")
    end
    if info.cityType == WorldCityType.Throne then
        buildingName = _lang("110070")
    elseif info.cityType == WorldCityType.Trebuchet then
        buildingName = _lang("110081")
    end
    local team = attacker and attacker.team or 0
    local isTeamAtt = team ~= 0
    if _type == 0 or _type == 1 then
        if defenderName == "" and _type == 0 then
            contentStr = _lang_2("110111", attackerNameStr, buildingName)
        else
            local didArr = _type == 0 and {"110106","110105"} or {"110108","110107"}
            if isTeamAtt then
                contentStr = _lang_3(didArr[1], attackerNameStr, buildingName, defenderNameStr)
            else
                contentStr = _lang_3(didArr[2], attackerNameStr, buildingName, defenderNameStr)
            end
        end
        if attackerName == usrName or (selfAllianceUid ~= "" and selfAllianceUid == attackerAllianceUid) then
            infoColor = _type == 0 and 0 or 1
        elseif defenderName == usrName or (selfAllianceUid ~= "" and selfAllianceUid == defenderAllianceUid) then
            infoColor = _type == 0 and 1 or 0
        end
    elseif _type == 3 then
        if isTeamAtt then
            contentStr = _lang_3("9201238", attackerNameStr, buildingName, defenderNameStr)
        else
            contentStr = _lang_3("9201237", attackerNameStr, buildingName, defenderNameStr)
        end
        if attackerName == usrName or (selfAllianceUid ~= "" and selfAllianceUid == attackerAllianceUid) then
            infoColor = 1
        end
    elseif _type == 4 then
        if buildingState == 1 then
            contentStr = _lang_2("53139875", ownerName, buildingName)
        elseif buildingState == 2 then
            contentStr = _lang_1("53139876", buildingName)
        end
        infoColor = 1
    else
        if attackerName == usrName or (selfAllianceUid ~= "" and selfAllianceUid == attackerAllianceUid) 
            or PlayerInfoController:getGmFlag() == 1 then
            contentStr = _lang_2("110109", attackerNameStr, buildingName)
            infoColor = 0
        end
    end
    
    self.ui.m_contentTxt:setString(contentStr)
    if infoColor == 1 then
        self.ui.m_contentTxt:setColor(cc.c3b(255,0,0))
    elseif infoColor == 2 then
        self.ui.m_contentTxt:setColor(cc.c3b(255,255,255))
    else
        self.ui.m_contentTxt:setColor(cc.c3b(0,255,0))
    end
    self.ui.m_timeTxt:setString(CCCommonUtilsForLua:call("timeStampToDate", _time))
end

function ThroneInfoCell:refreshKingRecord(info, idx)
    local _color = idx == 1 and cc.c3b(18,195,38) or cc.c3b(188,188,188)
    for index = 1, 3 do
        self.ui["m_txt" .. index]:setColor(_color)
    end

    local _time = atoi(info.kTime)/1000
    self.ui.m_txt1:setString(_lang_1("110132", CC_ITOA(info.kPeriodId)))
    local timeStr = CCCommonUtilsForLua:call("timeStampToYMD", _time)
    self.ui.m_txt2:setString(_lang_1("110133", timeStr))
    local name = ""
    if info.kAbbr ~= "" then
        name = "(" .. info.kAbbr .. ")"
    end
    name = name .. info.kName
    self.ui.m_txt3:setString(name)
    local pic = info.kPic
    if pic == "" or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    self.ui.m_headNode:removeAllChildren()

    local picSpr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType_HEAD_ICON)
    picSpr:setScale(0.54)
    self.ui.m_headNode:addChild(picSpr)
    local m_picVer = info.kPicVer
    if CCCommonUtilsForLua:call("isUseCustomPic", m_picVer) then
        local m_headImgNode = HFHeadImgNode:call("create")
        m_headImgNode:call("initHeadImgUrl2", self.ui.m_headNode, CCCommonUtilsForLua:call("getCustomPicUrl", info.kUid, m_picVer), 1.0, 73, true)
    end
end

function ThroneInfoCell:setUI(allianceIconNode)
    local info = self.m_data
    if allianceIconNode then
        allianceIconNode:removeAllChildren()
        local icon = info.icon
        if not icon then icon = "Allance_flay" end
        local flag = AllianceFlagPar:call("create", icon..".png")
        flag:setScale(0.3)
        allianceIconNode:addChild(flag)
    end

    local showType = info.showType
    local lbAbbr = self.ui["m_lbAbbr"..showType]
    local lbName = self.ui["m_lbName"..showType]
    local bTimeTxt1 = self.ui["m_lbTimeTxt"..showType.."_1"]
    local bTimeTxt2 = self.ui["m_lbTimeTxt"..showType.."_2"]
    local lbTime1 = self.ui["m_lbTime"..showType.."_1"]
    local lbTime2 = self.ui["m_lbTime"..showType.."_2"]
    
    if showType == 1 then
        local noCurOccupy = string.isNilOrEmpty(info.uuid)
        self.ui["m_content"..showType]:setVisible(not noCurOccupy)
        if noCurOccupy then
            self.ui["m_lbTip"..showType]:setString(getLang("52793458"))
        end
        self.ui["m_lbTip"..showType]:setVisible(noCurOccupy)
    end
    local abbrStr = string.isNilOrEmpty(info.abbr) and "" or string.format("[%s] ",info.abbr)
    local allianceNameStr = info.allianceName or ""
    local nameStr = abbrStr..allianceNameStr
    lbAbbr:setString(nameStr)
    local leaderNameStr = info.leaderName or ""
    bTimeTxt1:setString(getLang("52793426"))
    self.ui["m_lbTime"..showType.."_1"]:setString(format_time(info.totalHoldSeconds))
    local kingdomStr = info.serverId and string.format("#%d", info.serverId) or ""
    self.ui["m_lbKingdom"..showType]:setString(kingdomStr)
    if showType==1 then
        if info.subType==1 then
            bTimeTxt2:setString(getLang("52793427"))
            lbTime2:setString(format_time(info.continuousHoldSeconds))
        end
        bTimeTxt2:setVisible(info.subType==1)
        lbTime2:setVisible(info.subType==1)
    elseif showType==2 then
        bTimeTxt2:setString(getLang("52793468").." "..leaderNameStr)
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

return ThroneInfoCell