--[[ 
    通用邮件
    @author: Awen
    @date: 2020-06-15
 ]]
local MailCommonView = class("MailCommonView", function() return PopupBaseView:create() end)
local json = require("CommonLib.dkjson")

function MailCommonView.create(mailInfo)
    local view = MailCommonView.new()
    Drequire("game.Mail.common.MailCommonView_ui"):create(view, 5)
    if view:initView(mailInfo) == false then
        return nil
    end
    return view
end

function MailCommonView:initView(mailInfo)
    -- Dprint("MailCommonView:initView")
    if mailInfo == nil then
        return false
    end
    self.mailInfo = mailInfo
    self.isGetReward = false

    registerTouchHandler(self)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 8, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    CCLoadSprite:call("doResourceByCommonIndex", 504, true)

    local mailType = self.mailInfo:getProperty("type")
    local mailTitle = self.mailInfo:getProperty("title")
    local mailFromName = self.mailInfo:getProperty("fromName")
    local mailUid = self.mailInfo:getProperty("uid")
    -- 标题
    if mailType == MailType.MAIL_ALLIANCEAPPLY
        or mailType == MailType.MAIL_ALLIANCE_RANKCHANGE
        or mailType == MailType.MAIL_ALLIANCE_OFFICER
        or mailType == MailType.MAIL_DETECT
        or mailType == MailType.MAIL_ALLIANCE_KICKOUT
        or mailType == MailType.MAIL_REFUSE_ALL_APPLY
        then
        self.ui.m_labelTitle:setString(mailTitle)
    elseif mailType == MailType.MAIL_ALLIANCEINVITE then
        self.ui.m_labelTitle:setString(getLang("102394"))   --102394=联盟邀请函
    elseif mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE then
        self.ui.m_labelTitle:setString(getLang("102394"))   --102394=联盟邀请函
    elseif mailType == MailType.MAIL_INVITE_TELEPORT then
        self.ui.m_labelTitle:setString(getLang("115295"))   --115295=迁城邀请
    else
        self.ui.m_labelTitle:setString(mailFromName)
    end

    -- 标题2
    self.ui.m_labelTitle2:setString(mailTitle)
    -- 日期
    local stamp = self.mailInfo:getProperty("createTime")
    self.ui.m_labelDate:setString(CCCommonUtilsForLua:call("timeStampToDate", stamp/1000))

    local heightTitle2 = self.ui.m_labelTitle2:getContentSize().height
    local heightDate = self.ui.m_labelDate:getContentSize().height
    local viewSize = self.ui.m_nodeList:getContentSize()
    if heightTitle2 > heightDate then
        self.ui.m_nodeContent:setPositionY(self.ui.m_nodeContent:getPositionY() - heightTitle2 + heightDate)
        viewSize.height = viewSize.height - heightTitle2 + heightDate
        self.ui.m_nodeList:setContentSize(viewSize)
    end

    -- 名称
    local nameExp = mailFromName
    local alliance = self.mailInfo:getProperty("alliance")
    if string.isNilOrEmpty(alliance) == false then
        nameExp = string.format("(%s)%s", alliance, nameExp)
    end
    self.ui.m_labelName:setString(nameExp)

    if mailType == MailType.MAIL_Alliance_ALL then
        self.ui.m_labelName:setString(string.format("%s%s", nameExp, getLang("105589")))  --105589=（对全体发送）
    elseif mailType == MailType.MAIL_INVITE_TELEPORT then
        self.ui.m_labelName:setString(self.mailInfo:getProperty("inviterName"))
    end

    -- 头像
    local picVer = 0
    local uid = ""
    local pic = "guidePlayerIcon"
    if mailType ~= MailType.MAIL_USER
        and mailType ~= MailType.MAIL_SELF_SEND
        and mailType ~= MailType.MAIL_ALLIANCEINVITE
        and mailType ~= MailType.MAIL_ALLIANCEEMPLOYINVITE
        and mailType ~= MailType.MAIL_MOD_SEND
        and mailType ~= MailType.MAIL_MOD_PERSONAL
        and mailType ~= MailType.MAIL_ALLIANCEAPPLY
        and mailType ~= MailType.MAIL_INVITE_TELEPORT
        and mailType ~= MailType.MAIL_ALLIANCE_KICKOUT
        and mailType ~= MailType.MAIL_REFUSE_ALL_APPLY
        and mailType ~= MailType.MAIL_ALLIANCE_OFFICER
        then
        if self.mailInfo:getProperty("fromName") == getLang("3140051") then --3140051=诺维雅
            pic = "mail_princessIcon"
        elseif mailType == MailType.MAIL_DETECT then
            if mailTitle == getLang("164182") or mailTitle == getLang("164542") then    --164182=城堡被轰炸报告   164542=大炮轰炸报告
                pic = "alliance_cannon"
            end
        end
    else
        picVer = self.mailInfo:getProperty("picVer")
        uid = self.mailInfo:getProperty("fromUid")
        pic = self.mailInfo:getProperty("pic")
    end
    local picCircleSpr = PicCircleSprite:call("create", pic, picVer, uid)
    self.ui.m_nodeHead:addChild(picCircleSpr)

    -- 
    self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setDirection(1)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(self.m_scrollView)
    self.nodeList = CCNode:create()
    self.m_scrollView:addChild(self.nodeList)

    if self.mailInfo:getProperty("isReadContent") then
        self:refreshView()
    else
        MailController:call("readMailFromServer", mailUid, tostring(mailType))
        GameController:call("getInstance"):call("showWaitInterface")
    end

    -- 侮辱英雄动画
    local heroInsultType = self.mailInfo:getProperty("heroInsultType")
    if heroInsultType ~= -1 then
        local insultAni = getHeroInsultAnimation(heroInsultType)
        if insultAni == nil then
            return
        end

        self.ui.m_nodeAnim:addChild(insultAni)

        local dt = 1.0
        if heroInsultType == 1 then
            dt = 0.1
        end
        self.ui.m_nodeAnim:stopAllActions();
        local shake = CCShake:call("create", 1.0, 20.0)
        local delay = cc.DelayTime:create(dt)
        local animation = cc.Sequence:create(delay,shake)
        self.ui.m_nodeAnim:runAction(animation)
    end

    self.ui.m_nodeArrow:setVisible(false)
    if isFunOpenByKey("mail_optimize") then
        local mails = MailController:call("getInstance"):call("getMailList")
        if mails then
            self.mailList = arrayToLuaTable(mails)

            for i,v in ipairs(self.mailList or {}) do
                if mailUid == v then
                    self.mailIndex = i
                    break
                end
            end

            if self.mailIndex then
                self.ui.m_nodeArrow:setVisible(true)
                if self.mailIndex > 1 then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowLeft:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowLeft:setVisible(false)
                end

                if self.mailIndex < #self.mailList then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowRight:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowRight:setVisible(false)
                end
            end
        end
    end
    return true
end

function MailCommonView:refreshView()
    self.nodeList:removeAllChildren()
    local viewSize = self.ui.m_nodeList:getContentSize()

    local littleStr = ""
    local mbLevel = self.mailInfo:getProperty("mbLevel")
    if string.isNilOrEmpty(self.mailInfo:getProperty("rewardId")) == false and mbLevel > 0 and mbLevel >= FunBuildController:call("getMainCityLv") then
        -- 105784=该邮件奖励需要城堡达到{0}级方能领取
        littleStr = string.format("$s\r\n \r\n", getLang("105784", mbLevel))
    end

    local mailContents = self.mailInfo:getProperty("contents")
    if string.len(mailContents) > 0 then
        local FLAG = "{AucItemInfo="
        local posStart = string.find(mailContents, FLAG)
        if posStart then
            local posEnd = string.find(mailContents, "]}")
            if posEnd then
                local itemStart = posStart + 1 + string.len(FLAG)
                if itemStart < posEnd then
                    local itemId = string.sub(mailContents, itemStart, posEnd - 1)
                    local itemName = CCCommonUtilsForLua:call("getNameById", itemId)
                    local prefix = string.sub(mailContents, 0, posStart - 1)
                    local suffix = string.sub(mailContents, posEnd + 2)
                    mailContents = string.format("%s%s%s", prefix, itemName, suffix)
                end
            end
        end
    end

    local mailType = self.mailInfo:getProperty("type")
    self.totalHeight = 0
    local label
    if mailType == MailType.MAIL_ALLIANCEINVITE 
        or mailType == MailType.MAIL_ALLIANCEAPPLY 
        or mailType == MailType.MAIL_ALLIANCE_KICKOUT 
        or mailType == MailType.MAIL_REFUSE_ALL_APPLY 
        or mailType == MailType.MAIL_ALLIANCEEMPLOYINVITE
    then
        local node = Drequire("game.Mail.common.MailCommonAllianceNode").create(self.mailInfo, mailType)
        self.totalHeight = self.totalHeight + node:getContentSize().height
        self.nodeList:addChild(node)

    elseif mailType == MailType.MAIL_INVITE_TELEPORT then
        local node = Drequire("game.Mail.common.MailInviteTeleportNode").create(self.mailInfo)
        self.totalHeight = self.totalHeight + node:getContentSize().height
        self.nodeList:addChild(node)

    else
        local textTemp = string.format("%s%s", littleStr, mailContents)
        -- textTemp = '"领主大人，虚弱的烈阳火龙在<a href=\\"worldboss">(595,1152)</a>出现！快带领您的部队将其消灭！<a href=\\"worldboss">(595,1152)</a>"'
        if string.isNilOrEmpty(textTemp) == false then
            textTemp = string.gsub(textTemp, "<<", "《")
            textTemp = string.gsub(textTemp, ">>", "》")
            textTemp = string.gsub(textTemp, "\n\n", "\n \n")

            local findString1 = "%[color="
            local pos1 = string.find(textTemp, findString1)
            while pos1 do
                local subStr1 = string.sub(textTemp, 0, pos1 - 1)
                local subStr2 = string.sub(textTemp, pos1 + string.len(findString1) - 1)
                local _pos1 = string.find(subStr2, '%]')
                local subColor = string.sub(subStr2, 0, _pos1 - 1)
                local subColor1 = string.sub(subColor, 0, 2)
                local subColor2 = string.sub(subColor, 3)
                local _pos2 = string.find(subStr2, '%[/color%]')
                local subValue = string.sub(subStr2, _pos1 + 1, _pos2 - 1)
                local subEnd = string.sub(subStr2, _pos2 + 8)
                textTemp = string.format("%s<c %s%s>%s<c 380800ff>%s", subStr1, subColor2, subColor1, subValue, subEnd)

                pos1 = string.find(textTemp, findString1)
            end

            findString1 = '<a href="'
            local findString2 = '">'
            local findString3 = "</a>"
            pos1 = string.find(textTemp, findString1)
            if pos1 == nil then
                findString1 = '<a href=\\"'
                pos1 = string.find(textTemp, findString1)
            end
            if pos1 == nil then
                findString1 = '<a href=\\\\"'
                pos1 = string.find(textTemp, findString1)
            end
            local pos2 = string.find(textTemp, findString2)
            local pos3 = string.find(textTemp, findString3)

            local showText = ""
            local linkIndex = 1
            while pos1 and pos2 and pos3 do
                local subStr1 = string.sub(textTemp, 0, pos1 - 1)
                pos1 = pos1 + string.len(findString1)
                local subStr2 = string.sub(textTemp, pos1, pos2 - 1)
                pos1 = pos2 + string.len(findString2)
                local subStr3 = string.sub(textTemp, pos1, pos3 - 1)
                pos1 = pos3 + string.len(findString3)
                textTemp = string.sub(textTemp, pos1)
                
                self.linkList = self.linkList or {}
                table.insert(self.linkList, {url = subStr2, param = subStr3})
                showText = string.format("%s%s<c 0000ffff><h %s@%d><c 380800ff>", showText, subStr1, subStr3, linkIndex)
                linkIndex = linkIndex + 1

                pos1 = string.find(textTemp, findString1)
                pos2 = string.find(textTemp, findString2)
                pos3 = string.find(textTemp, findString3)
            end

            -- 检查showText中特殊的<>
            findString1 = '<'
            pos1 = string.find(showText, findString1)
            local index = 0
            while pos1 do
                pos1 = pos1 + 1
                local char = string.sub(showText, pos1, pos1)
                if char == 'c' or char == 's' or char == 'h' or char == 'n' or char == '$' or char == 'p' then
                    pos1 = string.find(showText, findString1, pos1)
                else
                    local subStr1 = string.sub(showText, 0, pos1 - 2)
                    local subStr2 = string.sub(showText, pos1)
                    showText = string.format("%s %s", subStr1, subStr2)
                    pos1 = string.find(showText, findString1, pos1)
                end
                index = index + 1
                if index > 100 then
                    break
                end
            end

            index = 0
            findString1 = '<'
            findString2 = '>'
            pos1 = string.find(showText, findString1)
            local pos2 = string.find(showText, findString2)
            while pos2 do
                if pos1 == nil or pos1 > pos2 then
                    local subStr1 = string.sub(showText, 0, pos2 - 1)
                    local subStr2 = string.sub(showText, pos2 + 1)
                    showText = string.format("%s %s", subStr1, subStr2)
                end
                pos1 = string.find(showText, findString1, pos2)
                pos2 = string.find(showText, findString2, pos2 + 1)
                index = index + 1
                if index > 100 then
                    break
                end
            end
            
            -- 检查textTemp中特殊的<>
            findString1 = '<'
            pos1 = string.find(textTemp, findString1)
            index = 0
            while pos1 do
                pos1 = pos1 + 1
                local char = string.sub(textTemp, pos1, pos1)
                if char == 'c' or char == 's' or char == 'h' or char == 'n' or char == '$' or char == 'p' then
                    pos1 = string.find(textTemp, findString1, pos1)
                else
                    local subStr1 = string.sub(textTemp, 0, pos1 - 2)
                    local subStr2 = string.sub(textTemp, pos1)
                    textTemp = string.format("%s %s", subStr1, subStr2)
                    pos1 = string.find(textTemp, findString1, pos1)
                end
                index = index + 1
                if index > 100 then
                    break
                end
            end

            index = 0
            findString1 = '<'
            findString2 = '>'
            pos1 = string.find(textTemp, findString1)
            pos2 = string.find(textTemp, findString2)
            while pos2 do
                if pos1 == nil or pos1 > pos2 then
                    local subStr1 = string.sub(textTemp, 0, pos2 - 1)
                    local subStr2 = string.sub(textTemp, pos2 + 1)
                    textTemp = string.format("%s %s", subStr1, subStr2)
                end
                pos1 = string.find(textTemp, findString1, pos2)
                pos2 = string.find(textTemp, findString2, pos2 + 1)
                index = index + 1
                if index > 100 then
                    break
                end
            end

            local width = 550
            showText = string.format("<s 22><c 380800ff>%s%s", showText, textTemp)
            label = IFHyperlinkText:call("create", showText, cc.size(width, 0))
            label:setAnchorPoint(ccp(0, 1))
            label:setPosition(ccp((viewSize.width - width) / 2, -self.totalHeight))
            if linkIndex > 1 then
                local function onRegisterHyper(param) self:onClickHyperlink(param) end
                local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
                label:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
            end
            self.nodeList:addChild(label)
            self.totalHeight = self.totalHeight + label:getContentSize().height
        end
    end

    self:refreshReward(viewSize)
    self:setButtons(viewSize)
    self:addAlliancePoint()
    self:addDrawCode()

    self.totalHeight = self.totalHeight + 100
    self.nodeList:setPositionY(self.totalHeight)
    self.m_scrollView:setContentSize(cc.size(viewSize.width, self.totalHeight))
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - self.totalHeight))
end

function MailCommonView:refreshReward(viewSize)
    local rewardId = self.mailInfo:getProperty("rewardId")
    if string.isNilOrEmpty(rewardId) == false then
        local rewardList = string.split(rewardId, "|")

        local cellHeight = 120
        local iconSize = 94
        local iconBgSize = 90
        local layerBgHeight = #rewardList * cellHeight
        self.totalHeight = self.totalHeight + 5
        local layerBg = cc.LayerColor:create()
        layerBg:setOpacity(40)
        layerBg:setColor(cc.c3b(127, 87, 0))
        layerBg:setContentSize(CCSize(viewSize.width, layerBgHeight))
        layerBg:setAnchorPoint(ccp(0, 1))
        layerBg:setPosition(ccp(0, -self.totalHeight - layerBgHeight))
        layerBg:ignoreAnchorPointForPosition(true)
        self.nodeList:addChild(layerBg)

        local isRewardStatus = self.mailInfo:getProperty("rewardStatus") == 1
        for _,v in ipairs(rewardList or {}) do
            if string.isNilOrEmpty(v) == false then
                local rewardDetail = string.split(v, ",")
                local type
                local itemId
                local num
                if #rewardDetail >= 3 then
                    type = RewardController:call("getTypeByName", tostring(rewardDetail[1]))
                    itemId = rewardDetail[2]
                    if rewardDetail[1] == "goods" then
                        type = getRewardType(itemId)
                    end
                    num = rewardDetail[3]
                end

                local cellNode = CCNode:create()
                local picNode = CCNode:create()
                picNode:setPosition(ccp(67, 57))
                cellNode:addChild(picNode)
                local iconBg = CCLoadSprite:createSprite("icon_kuang.png")
                iconBg:setPositionX(1)
                CCCommonUtilsForLua:call('setSpriteMaxSize', iconBg, iconSize + 2)
                picNode:addChild(iconBg)

                local nameStr = ""
                local iconSpr
                if type == RewardTypeConfig.R_GOODS then
                    nameStr = CCCommonUtilsForLua:call("getNameById", itemId)
                    CCCommonUtilsForLua:createGoodsIcon(itemId, picNode, CCSize(iconBgSize, iconBgSize))
                    iconSpr = picNode:getChildByTag(GOODS_ICON_TAG)
                    
                elseif type == RewardTypeConfig.R_GENERAL then
                    nameStr = CCCommonUtilsForLua:call("getNameById", itemId)

                    local info = ToolController:call("getToolInfoByIdForLua", itemId)
                    if info then
                        local bgName = CCCommonUtilsForLua:call("getToolBgByColor", info:getProperty("color"))
                        local bgSpr = CCLoadSprite:createSprite(bgName)
                        CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                        picNode:addChild(bgSpr)
                    end
                    local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                    if picName == ".png" then
                        picName = "no_iconFlag.png";
                    end
                    iconSpr = CCLoadSprite:createSprite(picName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)

                elseif type == RewardTypeConfig.R_DRAGON_SKILL_ID then
                    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
                    nameStr = CCCommonUtilsForLua:call("getNameById", itemId)

                    local color = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",itemId,"quality")
                    local bgName = CCCommonUtilsForLua:call("getToolBgByColor", atoi(color))
                    local bgSpr = CCLoadSprite:createSprite(bgName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                    picNode:addChild(bgSpr)

                    local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                    if picName == ".png" then
                        picName = "no_iconFlag.png";
                    end
                    iconSpr = CCLoadSprite:createSprite(picName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)

                elseif type == RewardTypeConfig.R_EQUIP then
                    local info = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(itemId)) 
                    if info then
                        nameStr = string.format("%s  Lv.%d", getLang(info:call("getName")), info:call("getLevel"))
                        local bgName = CCCommonUtilsForLua:call("getToolBgByColor", info:call("getColor"))
                        local bgSpr = CCLoadSprite:createSprite(bgName)
                        CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                        picNode:addChild(bgSpr)

                        local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                        if picName == ".png" then
                            picName = "no_iconFlag.png";
                        end
                        iconSpr = CCLoadSprite:createSprite(picName, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
                        CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                        picNode:addChild(iconSpr)
                    end

                elseif type == RewardTypeConfig.R_ARMY then
                    nameStr = ArmyController:call("getArmyNameById", itemId)
                    local picName = ArmyController:call("getArmyIconById", itemId)
                    iconSpr = CCLoadSprite:createSprite(picName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)

                elseif type == RewardTypeConfig.R_EQUIPMENT_GEM then
                    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
                    nameStr = CCCommonUtilsForLua:call("getNameById", itemId)
                    local color = CCCommonUtilsForLua:call("getPropByIdGroup","gem",itemId,"color")
                    local bgName = CCCommonUtilsForLua:call("getToolBgByColor", atoi(color))
                    local bgSpr = CCLoadSprite:createSprite(bgName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                    picNode:addChild(bgSpr)

                    local picName = CCCommonUtilsForLua:call("getIcon", itemId)
                    if picName == ".png" then
                        picName = "no_iconFlag.png";
                    end
                    iconSpr = CCLoadSprite:createSprite(picName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)
                elseif type == RewardTypeConfig.R_DECORATIONS then
                    local ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
                    local config = ctl:findConfigById(itemId)
                    nameStr = getLang(config.name)
                    local bgName = CCCommonUtilsForLua:call("getToolBgByColor", atoi(config.quality))
                    local bgSpr = CCLoadSprite:createSprite(bgName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                    picNode:addChild(bgSpr)
    
                    iconSpr = CCLoadSprite:createSprite(config.icon .. ".png")
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)
                elseif type == RewardTypeConfig.R_OUTLAND_ITEM then
                    local model = OLegendItemController:getInstance():getItemModle()
                    local config = model:getItemConfig(itemId)
                    nameStr = getLang(config.name)
                    local bgName = CCCommonUtilsForLua:call("getToolBgByColor", atoi(config.color))
                    local bgSpr = CCLoadSprite:createSprite(bgName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', bgSpr, iconBgSize)
                    picNode:addChild(bgSpr)
    
                    iconSpr = CCLoadSprite:createSprite(config.icon .. ".png")
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)
                else
                    nameStr = RewardController:call("getNameByType", type, 0)
                    local picName = RewardController:call("getPicByType", type, -1)
                    iconSpr = CCLoadSprite:createSprite(picName)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, iconSize)
                    picNode:addChild(iconSpr)
                end

                if isRewardStatus and iconSpr then
                    CCCommonUtilsForLua:setSpriteGray(iconSpr, true)
                end

                local labelName = cc.Label:create()
                labelName:setString(nameStr)
                labelName:setSystemFontSize(22)
                labelName:setColor(cc.c3b(125,98,63))
                labelName:setAnchorPoint(ccp(0, 0.5))
                labelName:setPosition(ccp(120, 60))
                labelName:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
                cellNode:addChild(labelName)

                if num then
                    local labelNum = cc.Label:create()
                    labelNum:setString(string.format("x%s", CC_CMDITOA(num)))
                    labelNum:setSystemFontSize(22)
                    labelNum:setColor(cc.c3b(156,18,0))
                    labelNum:setAnchorPoint(ccp(1, 0.5))
                    labelNum:setPosition(ccp(viewSize.width - 30, 60))
                    labelName:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
                    cellNode:addChild(labelNum)
                end
                
                self.totalHeight = self.totalHeight + cellHeight
                cellNode:setPositionY(-self.totalHeight)
                self.nodeList:addChild(cellNode)
            end
        end
    end
end

function MailCommonView:addAlliancePoint()
    local alliancePointType = self.mailInfo:getProperty("alliancePointType")
    if isFunOpenByKey("alliance_mark_new") and alliancePointType >= 1 and alliancePointType <= 5 then
        CCLoadSprite:call("loadDynamicResourceByName", "allianceMark_icons_face")
        local bg = CCLoadSprite:createSprite("lmbj_icon_bk.png")
        bg:setPosition(ccp(320, -118))
        self.nodeList:addChild(bg)
        local icon = CCLoadSprite:createSprite(string.format("lmbj_icon_0%d.png", alliancePointType))
        icon:setPosition(ccp(320, -100))
        self.nodeList:addChild(icon)
        
        self.totalHeight = self.totalHeight + 150
    end
end

function MailCommonView:addDrawCode()
    local drawCode = self.mailInfo:getProperty("drawCode")
    if string.isNilOrEmpty(drawCode) == false then
        self.ui.m_lineDrawCode:setString("________________")
        self.ui.m_nodeDrawcode:removeFromParent()
        self.ui.m_nodeDrawcode:setVisible(true)
        self.ui.m_nodeDrawcode:setPosition(ccp(290, -self.totalHeight))
        self.totalHeight = self.totalHeight + 100
        self.nodeList:addChild(self.ui.m_nodeDrawcode)
    end
end

function MailCommonView:setButtons(viewSize)
    local mailType = self.mailInfo:getProperty("type")

    local btnSize = CCSize(170, 64)
    local nodeBtns = CCNode:create()

    if mailType == MapType.MAIL_USER or mailType == MapType.MAIL_Alliance_ALL then
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn04.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnBlock() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        if GlobalData:call("shared"):call("isShield", self.mailInfo:getProperty("fromUid")) then
            btn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(btn, getLang("101219"))       -- 101219=已屏蔽用户
        else
            CCCommonUtilsForLua:setButtonTitle(btn, getLang("105312"))       -- 105312=屏蔽
        end
        nodeBtns:addChild(btn)
    end

    local rewardId = self.mailInfo:getProperty("rewardId")
    local contents = self.mailInfo:getProperty("contents")

    -- 申购商城
    if contents == getLang("52802743") or contents == getLang("52802744") then
        local btnReward = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btnReward:setPreferredSize(btnSize)
        btnReward:addHandleOfControlEvent(function(...) self:onClickBtnGoto(contents) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btnReward:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btnReward, getLang("106228"))       
        nodeBtns:addChild(btnReward)
    end

    if string.isNilOrEmpty(rewardId) == false and contents ~= getLang("101099") and contents ~= getLang("182252") then
        local btnReward = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btnReward:setPreferredSize(btnSize)
        btnReward:addHandleOfControlEvent(function(...) self:onClickBtnReward(btnReward) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btnReward:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btnReward, getLang("105572"))       -- 105572=收取
        if self.isGetReward or self.mailInfo:getProperty("rewardStatus") ~= 0 then
            btnReward:setEnabled(false)
        end
        nodeBtns:addChild(btnReward)
    end

    if self.mailInfo:getProperty("like") == 1 and (not GlobalData:call("isXiaoMiPlatForm")) then
        local iconName = "quest_facebook_icon1.png"
        local title = "107113"  --107113=LIKE
        if GlobalData:call("shared"):getProperty("analyticID") == "cn3" or GlobalData:call("shared"):getProperty("analyticID") == "cn1" then
            iconName = "weibo.png"
            title = "4100010"   --4100010=微博
        end
        local icon = CCLoadSprite:createSprite(iconName)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 80)

        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnLike() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btn, getLang(title))
        btn:setLabelAnchorPoint(ccp(0.35, 0.5))
        icon:setPosition(ccp(30, btnSize.height / 2 + 2))
        btn:addChild(icon)
        nodeBtns:addChild(btn)
    end

    -- 去捐献
    if self.mailInfo:getProperty("goToDonate") == 1 then
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnDonate() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btn, getLang("115495"))       -- 115495=去捐献
        nodeBtns:addChild(btn)
    end

    -- 巨龙实物奖励添写邮寄地址按钮显示
    if self.mailInfo:getProperty("goToDragonMail") == 1 then
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnAddress() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btn, getLang("140349"))       -- 140349=填写地址
        nodeBtns:addChild(btn)
    end

    if mailType == MapType.MAIL_USER 
        or mailType == MapType.MAIL_Alliance_ALL 
        or (mailType == MapType.ALL_SERVICE and self.mailInfo:getProperty("reply") == 1) then
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn05.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnReply(btn) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btn, getLang("105506"))       -- 105506=回复
        nodeBtns:addChild(btn)

    elseif mailType == MapType.MAIL_ALLIANCE_PACKAGE then
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn05.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnReply(btn) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btn, getLang("101386"))      -- 101386=感谢
        btn:setEnabled(not self.mailInfo:getProperty("isThanks"))
        nodeBtns:addChild(btn)

    end

    if mailType == MapType.MAIL_ALLIANCE_OFFICER and AllianceManager:call("getInstance"):call("isMeAllianceLeader") then
        local uid = self.mailInfo:getProperty("uid")
        local m_maildeal = AllianceDutyController:call("getInstance"):getProperty("m_maildeal")
        if m_maildeal[uid] then
            local content = ""
            local mailList = GlobalData:call("shared"):getProperty("mailList")
            if mailList[uid] then
                content = mailList[uid]:getProperty("showContent")
            end

            local jsonObj = json.decode(content)
            if jsonObj then
                local officerType = jsonObj.officer or ""
                local list = string.split(officerType, "__")
                if #list ~= 0 then
                    officerType = list[1]
                end
                if officerType == "115632" then
                    AllianceDutyController:call("getInstance"):setProperty("m_mailOffId" ,"1")
                elseif officerType == "115633" then
                    AllianceDutyController:call("getInstance"):setProperty("m_mailOffId" ,"4")
                elseif officerType == "115634" then
                    AllianceDutyController:call("getInstance"):setProperty("m_mailOffId" ,"3")
                elseif officerType == "115635" then
                    AllianceDutyController:call("getInstance"):setProperty("m_mailOffId" ,"2")
                end

                if atoi(jsonObj.deal) == 1 then
                    AllianceDutyController:call("getInstance"):call("setMailDeal", uid, 1) 
                else
                    AllianceDutyController:call("getInstance"):call("setMailDeal", uid, 0) 
                end
            end
        end

        if self.mailInfo:getProperty("title") == getLang("115648") then --115648=职位申请函
            local btn1 = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
            btn1:setPreferredSize(btnSize)
            btn1:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
            CCCommonUtilsForLua:setButtonTitle(btn1, getLang("103774")) -- 103774=同意
            nodeBtns:addChild(btn1)
            
            local btn2 = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn05.png'))
            btn2:setPreferredSize(btnSize)
            btn2:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
            CCCommonUtilsForLua:setButtonTitle(btn2, getLang("105513")) -- 105513=邮件
            nodeBtns:addChild(btn2)
            
            local btn3 = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn02.png'))
            btn3:setPreferredSize(btnSize)
            btn3:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
            CCCommonUtilsForLua:setButtonTitle(btn3, getLang("103742")) -- 103742=拒绝
            nodeBtns:addChild(btn3)
            
            btn1:addHandleOfControlEvent(function(...) self:onClickBtnAgree(btn1, btn2, btn3) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
            btn2:addHandleOfControlEvent(function(...) self:onClickBtnMail() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
            btn3:addHandleOfControlEvent(function(...) self:onClickBtnRefuse(btn1, btn2, btn3) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

            if atoi(m_maildeal[uid]) == 1 then
                btn1:setEnabled(false)
                btn2:setEnabled(false)
                btn3:setEnabled(false)
            end
        end
    end

    -- 分享
    if self.mailInfo:getProperty("isShare") then
        local icon = CCLoadSprite:createSprite("facebook_icon.png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 50)

        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnShare() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btn, getLang("110145"))       -- 110145=分享荣耀
        btn:setLabelAnchorPoint(ccp(0.35, 0.5))
        icon:setPosition(ccp(30, btnSize.height / 2 + 2))
        btn:addChild(icon)
        nodeBtns:addChild(btn)
    end

    local btnMsg = nil
    self.allianceOrderType = 1-- -1
    local contents = self.mailInfo:getProperty("contents")
    if contents == getLang("115437") then       --115437=联盟的发展壮大，需要强大的资源支持。盟主需要你尽快 收集资源！
        btnMsg = getLang("115554")              --115554=去采集
        self.allianceOrderType = 0
    elseif contents == getLang("115438") then   --115438=为了联盟可以更快的发展并增加战斗力。盟主需要你集中力量 捐献科技！
        btnMsg = getLang("115495")              --115495=去捐献
        self.allianceOrderType = 1
    elseif contents == getLang("115439") then   --115439=联盟需要大家团结互助，共同发展。盟主需要你积极 帮助盟友！
        btnMsg = getLang("115555")              --115555=去帮助
        self.allianceOrderType = 2
    elseif contents == getLang("115440") then   --115440=最近战争频繁。盟主需要你派兵 建设联盟领地，保护联盟！
        btnMsg = getLang("115558")              --115558=去建造
        self.allianceOrderType = 3
    elseif contents == getLang("115441") then   --115441=战争的时候到了！盟主需要你主动 参与联盟战争！
        btnMsg = getLang("115556")              --115556=参与战争
        self.allianceOrderType = 4
    elseif contents == getLang("115442") then   --115442=联盟商店目前物资紧缺。盟主需要你帮助 补充联盟商店！
        btnMsg = getLang("115557")              --115557=去商店
        self.allianceOrderType = 5
    end

    if string.isNilOrEmpty(btnMsg) == false then
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'Mail_btn03.png'))
        btn:setPreferredSize(btnSize)
        btn:addHandleOfControlEvent(function(...) self:onClickBtnAllianceOrder() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Mail_btn06.png"), CCControlStateDisabled)
        CCCommonUtilsForLua:setButtonTitle(btn, btnMsg)
        nodeBtns:addChild(btn)
    end

    local middleX = viewSize.width / 2
	local children = nodeBtns:getChildren()
    local count = nodeBtns:getChildrenCount()
    if count == 1 then
        children[1]:setPositionX(middleX)
    elseif count == 2 then
        children[1]:setPositionX(middleX - 100)
        children[2]:setPositionX(middleX + 100)
    elseif count == 3 then
        children[1]:setPositionX(middleX - 200)
        children[2]:setPositionX(middleX)
        children[3]:setPositionX(middleX + 200)
    elseif count == 4 then
        children[1]:setPositionX(middleX - 200)
        children[2]:setPositionX(middleX)
        children[3]:setPositionX(middleX + 200)
        children[4]:setPosition(ccp(middleX, -btnSize.height - 10))
    end
    if count > 0 then
        self.totalHeight = self.totalHeight + 40
        nodeBtns:setPositionY(-self.totalHeight)
        self.nodeList:addChild(nodeBtns)
        if count >= 4 then
            self.totalHeight = self.totalHeight + 40 + btnSize.height + 10
        else
            self.totalHeight = self.totalHeight + 40
        end
    end
end

function MailCommonView:onEnter()
    registerScriptObserver(self, self.refreshView, "mailContentRead")
    registerScriptObserver(self, self.refreshView, "mailGetRewardRefresh")
end

function MailCommonView:onExit()
    unregisterScriptObserver(self, "mailContentRead")
    unregisterScriptObserver(self, "mailGetRewardRefresh")
end

function MailCommonView:onClickHyperlink(param)
    if table.isNilOrEmpty(self.linkList) == false then
        local data = self.linkList[atoi(param)]
        if table.isNilOrEmpty(data) == false then
            local linkUrl = data.url
            if "worldboss" == linkUrl then
                local text = string.sub(data.param, 2, string.len(data.param) - 1)
                local list = string.split(text, ',')
                if #list >= 2 then
                    local pos = ccp(atoi(list[1]), atoi(list[2]))
                    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                        WorldMapView:call("instance"):call("gotoTilePoint", pos)
                    else
                        local index = WorldController:call("getIndexByPoint", pos)
                        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
                    end
                    PopupViewController:call("forceClearAll", true)
                end
                return
            end

            -- 邮件调查问卷：解析 [txSurveyId=xxx] 参数
            local posTxSurvey = string.find(linkUrl, "%[txSurveyId=")
            if posTxSurvey then
                local baseUrl = string.sub(linkUrl, 1, posTxSurvey - 1)
                baseUrl = baseUrl:gsub("[?&]$", "")
                local rest = string.sub(linkUrl, posTxSurvey + 12)
                local surveyId = rest:match("^[^&%]]+")
                if surveyId and surveyId ~= "" then
                    local TXSurveyManager = Drequire("game.TXSurvey.TXSurveyManager")
                    TXSurveyManager.openRaw(surveyId, baseUrl)
                end
                return
            end

            local pos = string.find(linkUrl, "hyperJump")
            if pos then
                local list = string.split(linkUrl, ';')
                local hyperType = atoi(string.match(list[1], "%d+"))
                PopupViewController:call("removeAllPopupView")
                if hyperType == HyperType.HyperTypeActivity then
                    local activityData = ActivityController:call("getInstance"):call("getSortedActivityIds")
                    if activityData then
                        -- 获取活动的详细信息 请求后台
                        ActivityController:call("getInstance"):call("getActivityDetailInfo")
                        ActivityController.getInstance():shouActUIById(list[2])
                    end

                elseif hyperType == HyperType.HyperTypeBuilding then
                    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_MAIN then
                        local world = WorldMapView:call("instance")
                        if world then
                            world:call("leaveWorld")
                        else 
                            SceneController:call("gotoScene", SCENE_ID_MAIN)
                        end
                    else
                        CCCommonUtilsForLua.jumpToTarget(1, list[2])
                    end

                elseif hyperType == HyperType.HyperTypeWorldCoord then
                    local coordVer = string.split(list[2], ",")
                    if #coordVer == 2 then
                        local pos = ccp(atoi(coordVer[1]), atoi(coordVer[2]))
                        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                            WorldMapView:call("instance"):call("gotoTilePoint", pos)
                        else
                            local index = WorldController:call("getIndexByPoint", pos)
                            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
                        end
                    end

                elseif hyperType == HyperType.HyperTypeBag then
                    LuaController:call("openBagView", 0)

                elseif hyperType == HyperType.HyperTypeLiBao then
                    LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")

                elseif hyperType == HyperType.HyperTypeYueKa then
                    CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)

                elseif hyperType == HyperType.HyperTypeCommon then
                    if #list >= 3 then
                        CCCommonUtilsForLua.jumpToTarget(atoi(list[2]), list[3])
                    end

                elseif hyperType == HyperType.HyperTypeWebActivity then
                    local view = Drequire("game.activity.web.WebActivityView"):create(nil, list[2])
                    PopupViewController:addPopupInView(view)
                end
                return
            end

            pos = string.find(linkUrl, "goldBox")
            if pos then
                if isCrossServerNow() then
                    LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
                    return
                end
                local view = Drequire("game.CommonPopup.GoldBoxView"):create("57153")
                if view then
                    PopupViewController:addPopupInView(view)
                end
                return
            end

            pos = string.find(linkUrl, "SingleRechargeGift")
            if pos then
                local act = ActivityController:call("getActObj", "57190")
                if act and act:getProperty("endTime") then
                    local now = LuaController:call("getWorldTime")
                    if now >= act:getProperty("endTime") then
                        LuaController:flyHint("","",getLang("102517"))  --102517=活动暂未开启
                        return
                    end
                else
                    LuaController:flyHint("","",getLang("102517"))
                    return
                end
            
                local view = Drequire("game.activity.OneRecharge.OneRechargeView"):create()
                PopupViewController:addPopupInView(view)
                return
            end

            pos = string.find(linkUrl, "consumeActivity")
            if pos then
	            ActivityController.getInstance():openActUI("57159")
                return
            end

            pos = string.find(linkUrl, "elvahelp")
            if pos then
                FaqHelper:call("getInstance"):call("showCustomerConversation")
                return
            end

            pos = string.find(linkUrl, "MonthCardNoticeGo")
            if pos then
	            MonthCardController.getInstance():monthCardOrders("MonthCardView")
                return
            end

            pos = string.find(linkUrl, "%[action%-showQACommunity%]")
            if pos then
                FaqHelper:call("getInstance"):call("showQACommunity")
                return
            end

            local strReplace = function (arg1, arg2, arg3, arg4)
                local strStart = string.sub(arg1, 0, arg3 - 1)
                local strEnd = string.sub(arg1, arg4 + 1)
                return string.format("%s%s%s", strStart, arg2, strEnd)
            end

            local isNewScheme = false
            local posStart, posEnd, paramStr = string.find(linkUrl, "(%b[])")
            if paramStr == "[param-uid]" then
                isNewScheme = true
                local uid = GlobalDataCtr.getUuid()
                linkUrl = strReplace(linkUrl, uid, posStart, posEnd)

                posStart, posEnd, paramStr = string.find(linkUrl, "(%b[])")
            end

            if paramStr == "[param-name]" then
                isNewScheme = true
                local name = GlobalDataCtr.getPlayerName()
                linkUrl = strReplace(linkUrl, name, posStart, posEnd)
            end

            if isNewScheme == false then
                local gotoUrl
                pos = string.find(linkUrl, "%[")
                if pos then
                    gotoUrl = string.sub(linkUrl, 0, pos - 1)
                else
                    gotoUrl = linkUrl
                end

                posStart = string.find(linkUrl, "%[cokuid%]")
                if posStart then
                    local game_uid = CCUserDefault:sharedUserDefault():getStringForKey("game_uid", "")
                    local account_uuid = CCUserDefault:sharedUserDefault():getStringForKey("account_uuid", "")

                    local key = string.format("268nvt0x75z_m8rmklnvffhr0000gn%s%s", game_uid, account_uuid)
                    local md5 = require("CommonLib.md5")
                    local d = c_calculateMd5(key)
                    local s1 = string.sub(d, 1, 8)
                    local s2 = string.sub(d, 9, 16)
                    local s3 = string.sub(d, 17)
                
                    s3 = string.reverse(s3)
                    local sig = string.format("%s%s%s", s2, s3, s1)
                    local wtime = LuaController:call("getWorldTime")
                
                    key = string.format("Dfa3$56#@455^421liewang%s%s%d%s", game_uid, account_uuid, wtime, sig)
                    local t_md5_str = c_calculateMd5(key)
                
                    local posStart = string.find(linkUrl, "%[link=")
                    local posEnd = string.find(linkUrl, "/%]")
                    local subLink = ""
                    if posStart and posEnd then
                        subLink = string.sub(linkUrl, posStart + 6, posEnd)
                    end
    
                    gotoUrl = string.format("%s?uid=%s&uuid=%s&sig=%s&lang=%s&time=%d&token=%s&ref=%s",
                            gotoUrl, game_uid, account_uuid, sig, CCCommonUtilsForLua:call("getLanguage"), wtime, t_md5_str, subLink)
                end

                posStart = string.find(linkUrl, "%[info%-userId%]")
                if posStart then
                    local game_uid = CCUserDefault:sharedUserDefault():getStringForKey("game_uid", "")
                    gotoUrl = string.format("%s&userId=%s", gotoUrl, game_uid)
                end

                posStart = string.find(linkUrl, "%[info%-serverId%]")
                if posStart then
                    local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
                    gotoUrl = string.format("%s&serverId=s%d", gotoUrl, selfServerId)
                end
                linkUrl = gotoUrl
            end
            linkUrl = LuaController:call("encodeUrl", linkUrl)
            GameController:call("goTurntoUrl", linkUrl)
        end
    end
end

-- 点击屏蔽
function MailCommonView:onClickBtnBlock()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    local function confirmFunc()
        MailController:call("getInstance"):call("reqChatLock", self.mailInfo:getProperty("fromUid"))
        
        CCSafeNotificationCenter:postNotification("mailListChange")
        PopupViewController:call("goBackPopupView")
    end
    -- 105313=是否要屏蔽{0}，屏蔽后你将不会收到该领主的任何聊天信息和邮件，但是你可以在“设置-已屏蔽用户”解除对该领主的屏蔽。
    YesNoDialog:call("show", getLang("105313", self.mailInfo:getProperty("fromName")), cc.CallFunc:create(confirmFunc))
end

-- 点击领取奖励
function MailCommonView:onClickBtnReward(param)
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    local mbLevel = self.mailInfo:getProperty("mbLevel")
    if mbLevel > 0 and mbLevel >= FunBuildController:call("getMainCityLv") then
        -- 105784=该邮件奖励需要城堡达到{0}级方能领取
        LuaController:flyHint("", "", getLang("105784", mbLevel))
        return
    end
    self.isGetReward = true
    param:setEnabled(false)
    MailController:call("getInstance"):call("mailGetReward", self.mailInfo:getProperty("uid"), self.mailInfo:getProperty("type"))
end

-- 点击跳转
function MailCommonView:onClickBtnGoto(param)
    if param == getLang("52802743") or param == getLang("52802744") then
        CCCommonUtilsForLua.jumpToTarget( 7, "119" )
        return
    end
end

function MailCommonView:onClickBtnLike()
    if GlobalData:call("isXiaoMiPlatForm") or GlobalData:call("shared"):getProperty("analyticID") == "cn1" or  GlobalData:call("shared"):getProperty("analyticID") == "cn3" then
		GameController:call("goTurntoUrl", "https://weibo.com/liewangdefenzheng")
        return
    end

    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "es" then
		GameController:call("goTurntoUrl", "https://www.facebook.com/Clash-of-Kings-Espa%C3%B1ol-519397994874228/timeline/")
    elseif curLanguage == "pt" then
        GameController:call("goTurntoUrl", "https://m.facebook.com/Clash.Of.Kings.PT")
    elseif curLanguage == "de" then
        GameController:call("goTurntoUrl", "https://www.facebook.com/Clash-of-Kings-Deutschland-1429065620745662/timeline/")
    else
        GlobalData:call("shared"):setProperty("isBind", true)
        FBUtiliesInLua:call("fbLike")
    end
end

-- 点击联盟捐献
function MailCommonView:onClickBtnDonate()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    PopupViewController:call("removeAllPopupView")
    if CCCommonUtilsForLua:call("isTestPlatformAndServer", "alliance_science_ui") then
        local view = Drequire("game.alliance.AllianceScienceView"):create()
        PopupViewController:addPopupInView(view)
    else
        local dic = CCDictionary:create()
        dic:setObject(CCString:create("AllianceScienceView"), "name")
        LuaController:call("openPopViewInLua", dic)
    end
end

-- 点击填写地址
function MailCommonView:onClickBtnAddress()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    PopupViewController:call("removeAllPopupView")
    local dic = CCDictionary:create()
    dic:setObject(CCString:create("PlayerAddressInputView"), "name")
    LuaController:call("openPopViewInLua", dic)
end

-- 点击回复
function MailCommonView:onClickBtnReply(param)
    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    local mailType = self.mailInfo:getProperty("type")
    if mailType == MapType.MAIL_USER or mailType == MapType.MAIL_Alliance_ALL then
        PopupViewController:call("removeAllPopupView")
        local fromName = self.mailInfo:getProperty("fromName")
        local fromUid = self.mailInfo:getProperty("fromUid")
        MailController:call("getInstance"):call("openMailDialogViewFirst", fromName, fromUid)
    elseif mailType == MapType.ALL_SERVICE then
        local createTime = self.mailInfo:getProperty("createTime")
        local strPlanTag = self.mailInfo:getProperty("strPlanTag")
        local isBanMail = self.mailInfo:getProperty("isBanMail")
        FaqHelper:call("getInstance"):call("readMailPopUpViewshowConversationUtil", createTime, strPlanTag, isBanMail)
    elseif mailType == MapType.MAIL_ALLIANCE_PACKAGE then
        local crGroupId = self.mailInfo:getProperty("crGroupId")
        local uid = self.mailInfo:getProperty("uid")
        local array = CCArray:create()
        array:addObject(CCString:create(crGroupId))
        -- 101046=感谢亲爱的盟友赠送给我的{0}
        ChatController:call("getInstance"):call("sendCountryChat", getLang("101046", crGroupId), 2, 2 ,"", "101046", array, uid)
        
        LuaController:flyHint("", "", getLang("101049"))  --101049=已感谢您的盟友！
        param:setEnabled(false)
        self.mailInfo:setProperty("isThanks", true)
    end
end

function MailCommonView:onClickBtnRefuse(btn1, btn2, btn3)
    btn1:setEnabled(false)
    btn2:setEnabled(false)
    btn3:setEnabled(false)
    
    local uid = self.mailInfo:getProperty("uid")
    MailController2:call("getInstance"):call("setMailDealStatus", uid)
    
    local mailList = GlobalData:call("shared"):getProperty("mailList")
    if mailList[uid] then
        AllianceDutyController:call("getInstance"):call("setMailDeal", uid, 1) 
    end
end

-- 点击发邮件
function MailCommonView:onClickBtnMail()
    PopupViewController:call("removeAllPopupView")
    local fromName = self.mailInfo:getProperty("fromName")
    local fromUid = self.mailInfo:getProperty("fromUid")
    MailController:call("getInstance"):call("openMailDialogViewFirst", fromName, fromUid)
end

function MailCommonView:onClickBtnAgree(btn1, btn2, btn3)
    self:onClickBtnRefuse(btn1, btn2, btn3)
    
    local m_mailOffId = AllianceDutyController:call("getInstance"):getProperty("m_mailOffId") 
    if AllianceDutyController:call("getInstance"):call("isExistOffInfobyMail", m_mailOffId) then
        --115640=任命失败，该职位已有领主担任!
        YesNoDialog:call("show", getLang("115640"))
        return
    end

    local fromUid = self.mailInfo:getProperty("fromUid")
    local uid = self.mailInfo:getProperty("uid")
    AllianceDutyController:call("getInstance"):call("startleaderAppoint", fromUid, m_mailOffId, "1", uid) 
end

function MailCommonView:onClickBtnShare()
    GlobalData:call("shared"):setProperty("isBind", true)
    local link = ""
    if isAndroid() then
        link = "https://fb.me/789279541113368?from_feed=android_king"
    else
        link = "https://fb.me/789290781112244?from_feed=ios_king"
    end
    local fbIcon = "https://cok.eleximg.com/cok/img/King_Feed_1.png"
    local randFeed = math.random(0, 10000)
    if randFeed % 2 == 0 then
        -- 110146=现在，我，是国王！
        -- 110157=连年的征战没有消磨我的意志，而是令我更加强大，我，{0}，如今终于登上王座，成为了{1}服务器的王者！来吧我的朋友，分享我的荣耀。
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local text = getLang("110157", playerInfo:getProperty("name"), playerInfo:getProperty("selfServerId"))
		FBUtiliesInLua:call("fbPublishFeedDialog", "Clash Of Kings", getLang("110146"), text, link, fbIcon, 1)
    else
        -- 110147=我来，我见，我征服
        -- 110158=没有人相信我的力量，那我就用王冠证明给所有人看。如今我已加冕，这被征服的大地已经说明了一切。不服来战。
		FBUtiliesInLua:call("fbPublishFeedDialog", "Clash Of Kings", getLang("110147"), getLang("110158"), link, fbIcon, 1)
    end
end

function MailCommonView:onClickBtnAllianceOrder()
    PopupViewController:call("removeAllPopupView")
    if self.allianceOrderType == 0 then --去采集
        if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD then
            SceneController:call("gotoScene", SCENE_ID_WORLD)
        end
    elseif self.allianceOrderType == 1 then --去捐献
		self:onClickBtnDonate()
    elseif self.allianceOrderType == 2 then --去帮助
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceHelpView"), "name")
        LuaController:call("openPopViewInLua", dict)
    elseif self.allianceOrderType == 3 then --去建造
        if GlobalData:call("getPlayerInfo"):call("isInSelfServer") then
            local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
            local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceTerritoryView"), "name")
            dict:setObject(CCString:create(tostring(selfIndex)), "index")
            dict:setObject(CCString:create(tostring(false)), "isInTheWorld")
            LuaController:call("openPopViewInLua", dict)
        else
            LuaController:flyHint("", "", getLang("138064"))    --138064=战场内无法进行该操作
        end
    elseif self.allianceOrderType == 4 then --参与战争
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceWarView"), "name")
        LuaController:call("openPopViewInLua", dict)
    elseif self.allianceOrderType == 5 then --去商店
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceShopView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
end

-- 点击删除邮件
function MailCommonView:onClickBtnDelete()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    if self.mailInfo:getProperty("rewardStatus") == 0 and string.isNilOrEmpty(self.mailInfo:getProperty("rewardId")) == false then
        LuaController:flyHint("", "", getLang("105512"))    --105512=请领取奖励后再删除邮件！
        return
    end
    if self.mailInfo:getProperty("save") ~= 0 then
        LuaController:flyHint("", "", getLang("105575"))    --105575=邮件已锁定。
        return
    end

    -- 105570=您真的要删除该邮件吗？
    YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() 
        MailController:call("getInstance"):call("removeMail", self.mailInfo:getProperty("uid"), tostring(self.mailInfo:getProperty("type")))
        PopupViewController:call("goBackPopupView")
    end ), false)
end

function MailCommonView:onClickBtnDrawCode()
    CCDeviceForLua:call("clipboardSetText", self.mailInfo:getProperty("drawCode"))
    LuaController:flyHint("", "", getLang("105078"))    --105078=复制完成
end

function MailCommonView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function MailCommonView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function MailCommonView:onClickBtnRight()
    if self.mailList and self.mailIndex and self.mailIndex < #self.mailList then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex + 1])
        if self.mailIndex == #self.mailList - 2 then
            CCSafeNotificationCenter:postNotification("mailreloadmore")
        end
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

return MailCommonView
