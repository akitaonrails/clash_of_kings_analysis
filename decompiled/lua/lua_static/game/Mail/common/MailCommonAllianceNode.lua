--[[ 
    联盟通用邮件
    @author: Awen
    @date: 2020-06-19
 ]]
local MailCommonAllianceNode = class("MailCommonAllianceNode", function() return CCLayer:create() end)

function MailCommonAllianceNode.create(mailInfo, mailType)
    local node = MailCommonAllianceNode.new()
    Drequire("game.Mail.common.MailCommonAllianceNode_ui"):create(node, 0)
    node:initView(mailInfo, mailType)
    return node
end

function MailCommonAllianceNode:initView(mailInfo, mailType)
    Dprint("MailCommonAllianceNode:initView", mailType)
    self.mailInfo = mailInfo
    self.mailType = mailType

    local deal = self.mailInfo:getProperty("deal")
    if mailType == MailType.MAIL_ALLIANCEINVITE
        or mailType == MailType.MAIL_ALLIANCE_KICKOUT
        or mailType == MailType.MAIL_REFUSE_ALL_APPLY
        or mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE
    then
        self.ui.m_nodeInvite:setVisible(true)
        self.ui.m_nodeApply:setVisible(false)
        -- 联盟id和联盟所属服务器
        self.allianceId = self.mailInfo:getProperty("allianceId")
        self.allianceServerId = self.mailInfo:getProperty("allianceServerId")
        if mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
            self.ui.m_btnSendMail:setVisible(false)
        end
        -- 联盟旗帜
        local iconAlliance = self.mailInfo:getProperty("iconAlliance")
        local sprFlag
        if string.isNilOrEmpty(iconAlliance) then
            sprFlag = CCLoadSprite:createSprite("Allance_flay.png")
        else
            sprFlag = CCLoadSprite:createSprite(string.format("%s.png", iconAlliance))
        end
        self.ui.m_nodeFlag:removeAllChildren()
        self.ui.m_nodeFlag:addChild(sprFlag)
        -- 联盟名称
        local alliance = self.mailInfo:getProperty("alliance")
        local alliancename = self.mailInfo:getProperty("alliancename")
        if string.isNilOrEmpty(alliance) then
            self.ui.m_allianceName:setString(alliancename)
        else
            self.ui.m_allianceName:setString(string.format("(%s)%s", alliance, alliancename))
        end
        -- 盟主名称
        local learderName = self.mailInfo:getProperty("learderName")
        self.ui.m_allianceLeader:setString(learderName)
        -- 联盟战力
        local fightpower = self.mailInfo:getProperty("fightpower")
        self.ui.m_labelPower:setString(CC_CMDITOA(fightpower))
        -- 联盟人数
        local curMember = self.mailInfo:getProperty("curMember")
        local maxMember = self.mailInfo:getProperty("maxMember")
        self.ui.m_labelNum:setString(string.format("%d/%d", curMember, maxMember))
        -- 联盟语言
        local allianceLang = self.mailInfo:getProperty("allianceLang")
        if string.isNilOrEmpty(allianceLang) then
            allianceLang = "115600" --115600=全部语言
        end
        self.ui.m_labelLang:setString(getLang(allianceLang))

        CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnJoin, getLang("103741"))        --103741=加入
        
        if deal ~= 0 or mailType == MailType.MAIL_ALLIANCE_KICKOUT then
            self.ui.m_btnRefuse:setVisible(false)
            self.ui.m_btnSendMail:setVisible(false)
            self.ui.m_btnJoin:setVisible(false)
        end
        if mailType == MailType.MAIL_REFUSE_ALL_APPLY then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSendMail, getLang("115211"))       -- 115211=其他联盟
            self.ui.m_btnSendMail:setVisible(true)
            self.ui.m_btnRefuse:setVisible(false)
            self.ui.m_btnJoin:setVisible(false)
        end
    else
        self.ui.m_nodeInvite:setVisible(false)
        self.ui.m_nodeApply:setVisible(true)

        -- 申请人战力
        local applicantPower = self.mailInfo:getProperty("applicantPower")
        self.ui.m_labelPower2:setString(CC_CMDITOA(applicantPower))
        -- 申请人名称
        local applicantName = self.mailInfo:getProperty("applicantName")
        self.ui.m_labelPlayerName:setString(applicantName)

        local applicantPic = self.mailInfo:getProperty("applicantPic")
        -- local pic
        -- if GeneralManager:call("isSpeIcon", applicantPic) then
        --     pic = "g044_middle.png"
        -- else
        --     pic = applicantPic.."_middle.png"
        -- end

        local pic = CCCommonUtilsForLua:call("getGeneralMiddleIcon", applicantPic)

        local picSpr = CCLoadSprite:call("createSprite", pic)
        self.ui.m_nodeHead:removeAllChildren()
        self.ui.m_nodeHead:addChild(picSpr)

        self.ui.m_btnSendMail:setVisible(false)
        CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnJoin, getLang("115044"))        --115044=同意
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if deal ~= 0 or (not playerInfo:call("isInAlliance")) 
            or playerInfo:getProperty("allianceInfo"):getProperty("rank") < 4
        then
            self.ui.m_btnRefuse:setVisible(false)
            self.ui.m_btnJoin:setVisible(false)
        end
    end
    -- 联盟描述
    local contents = self.mailInfo:getProperty("contents")
    self.ui.m_labelDesc:setString(contents)
end

function MailCommonAllianceNode:onClickBtnRefuse()
    if self.mailType == MailType.MAIL_ALLIANCEINVITE 
    or self.mailType == MailType.MAIL_ALLIANCEAPPLY
    or self.mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
        self.ui.m_btnRefuse:setEnabled(false)
        local uid = self.mailInfo:getProperty("uid")
        MailController2:call("getInstance"):call("setMailDealStatus", uid)
        if self.mailType == MailType.MAIL_ALLIANCEINVITE then
            self.mailInfo:setProperty("deal", 1)
            MailController:call("getInstance"):call("reqRefuseInvite", uid)
        elseif self.mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
            local serverType = GlobalData:call("shared"):getProperty("serverType")
            if serverType >= ServerType.SERVER_BATTLE_FIELD then
                YesNoDialog:show(getLang("138064")) --138064=战场内无法进行该操作
                return
            end

            if  CCCommonUtilsForLua:call("isKuaFuWangZhan") then
                YesNoDialog:show(getLang("170048")) --170048=当前处于敌方王国内，无法进行此操作
                return
            end
            self.mailInfo:setProperty("deal", 1)
            local dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
            dbs10Ctrl:reqEmployeeReply(self.allianceId, self.allianceServerId, 1)
        else
            self.mailInfo:setProperty("deal", 1)
            local applicantId = self.mailInfo:getProperty("applicantId")
            MailController:call("getInstance"):call("reqRefuseAllianceApply", applicantId, uid)
        end

        PopupViewController:call("goBackPopupView")
    end
end

function MailCommonAllianceNode:onClickBtnSendMail()
    if self.mailType == MailType.MAIL_ALLIANCEINVITE 
    or self.mailType == MailType.MAIL_ALLIANCEAPPLY 
    or self.mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
        self.ui.m_btnSendMail:setEnabled(false)

        local serverType = GlobalData:call("shared"):getProperty("serverType")
        if serverType >= ServerType.SERVER_BATTLE_FIELD then
            YesNoDialog:show(getLang("138064")) --138064=战场内无法进行该操作
            return
        end
        
        if  CCCommonUtilsForLua:call("isKuaFuWangZhan") then
            YesNoDialog:show(getLang("170048")) --170048=当前处于敌方王国内，无法进行此操作
            return
        end

        if self.mailType == MailType.MAIL_ALLIANCEINVITE 
        or self.mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
            PopupViewController:call("removeAllPopupView")

            local fromName = self.mailInfo:getProperty("fromName")
            local fromUid = self.mailInfo:getProperty("fromUid")
            MailController:call("getInstance"):call("openMailDialogViewFirst", fromName, fromUid)
        end

    elseif self.mailType == MailType.MAIL_REFUSE_ALL_APPLY then
        LuaController:call("openJoinAllianceView")
    end
end

function MailCommonAllianceNode:onClickBtnJoin()
    if self.mailType == MailType.MAIL_ALLIANCEINVITE 
    or self.mailType == MailType.MAIL_ALLIANCEAPPLY 
    or self.mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
        self.ui.m_btnJoin:setEnabled(false)
        

        local uid = self.mailInfo:getProperty("uid")
        MailController2:call("getInstance"):call("setMailDealStatus", uid)

        local serverType = GlobalData:call("shared"):getProperty("serverType")
        if serverType >= ServerType.SERVER_BATTLE_FIELD then
            YesNoDialog:show(getLang("138064")) --138064=战场内无法进行该操作
            return
        end
        
        if  CCCommonUtilsForLua:call("isKuaFuWangZhan") then
            YesNoDialog:show(getLang("170048")) --170048=当前处于敌方王国内，无法进行此操作
            return
        end
        self.mailInfo:setProperty("deal", 1)
        if self.mailType == MailType.MAIL_ALLIANCEINVITE then
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            if playerInfo:call("isInAlliance") then
                LuaController:flyHint("", "", getLang("E100081"))   --E100081=您已经加入了一个联盟
                return
            end
            
            MailController:call("getInstance"):call("reqAllianceAcceptInvite", uid)
            GameController:call("getInstance"):call("showWaitInterface")
        elseif self.mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
            local dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
            dbs10Ctrl:reqEmployeeReply(self.allianceId, self.allianceServerId)
            PopupViewController:call("goBackPopupView")
        else
            local fromName = self.mailInfo:getProperty("fromName")
            local fromUid = self.mailInfo:getProperty("fromUid")
            MailController:call("getInstance"):call("openMailDialogViewFirst", fromName, fromUid)
            PopupViewController:call("goBackPopupView")
        end
    end
end

function MailCommonAllianceNode:onClickBtnFlag()
    -- Dprint('MailCommonAllianceNode:onClickBtnFlag', self.mailType)
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        if self.mailType == MailType.MAIL_ALLIANCEINVITE then
            local alliancename = self.mailInfo:getProperty("alliancename")
            MailController:call("getInstance"):call("reqGetAllianceList", alliancename, 1, 1)

        elseif self.mailType == MailType.MAIL_ALLIANCEAPPLY then
            local applicantId = self.mailInfo:getProperty("applicantId")
            if string.isNilOrEmpty(applicantId) == false then
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("RoleInfoView"), "name")
                dict:setObject(CCString:create(applicantId), "uid")
                LuaController:call("openPopViewInLua", dict)
            end
        end
    end
end

function MailCommonAllianceNode:joinSuccess()
    -- 115188=我来了，希望能和大家成为朋友，一起打造属于我们的帝国。
    -- 115181=系统
    local text = string.format("%s  (%s)", getLang("115188"), getLang("115181"))
    ChatController:call("getInstance"):call("sendCountryChat", text, 2, 2 ,"", "115188")
    
    if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        PopupViewController:call("removeAllPopupView")
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local allianceInfo = playerInfo:getProperty("allianceInfo")
    
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceInfoView"), "name")
        dict:setObject(allianceInfo, "info")
        dict:setObject(CCString:create("false"), "bRef")
        LuaController:call("openPopViewInLua", dict)
    end

    if CCCommonUtilsForLua:call("isFirstJoinAlliance") then
	    GameController:call("callXCApi", "action=joinAlliance_2")
    end
end

function MailCommonAllianceNode:showAllianceInfo(dict)
    local data = dictToLuaTable(dict)

    local allianceId = self.mailInfo:getProperty("allianceId")
    for _,v in ipairs(data.list or {}) do
        if v.uid == allianceId then
            local alliance = AllianceInfo:call("create")
            alliance:call("updateAllianceInfo", luaToDict(v))

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("CheckAllianceInfoView"), "name")
            dict:setObject(alliance, "AllianceInfo")
            LuaController:call("openPopViewInLua", dict)
            break
        end
    end
end

function MailCommonAllianceNode:onEnter()
    registerScriptObserver(self, self.joinSuccess, "MailCommonAllianceNode:joinSuccess")
    registerScriptObserver(self, self.showAllianceInfo, "MailCommonAllianceNode:showAllianceInfo")
end

function MailCommonAllianceNode:onExit()
    unregisterScriptObserver(self, "MailCommonAllianceNode:joinSuccess")
    unregisterScriptObserver(self, "MailCommonAllianceNode:showAllianceInfo")
end

return MailCommonAllianceNode