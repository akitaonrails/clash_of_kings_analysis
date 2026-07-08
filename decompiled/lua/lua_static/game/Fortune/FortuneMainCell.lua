local FortuneMainCell = class("FortuneMainCell", cc.TableViewCell)

function FortuneMainCell:create(idx)
    local cell = FortuneMainCell.new()
    Drequire("game.Fortune.FortuneMainCell_ui"):create(cell, 0)
    return cell
end

function FortuneMainCell:ctor()
    self.ctrl = require("game.Fortune.FortuneController").getInstance()
    self.m_new_fortune_view = CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view")
end

function FortuneMainCell:refreshCell(info, idx)
    self.m_info = info

    local picName = self.m_info.pic .. ".png"
	local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(pic, 80)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(pic)

    local picVer = atoi(self.m_info.picVer)
    local uid = self.m_info.uid
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
    end

    self.ui.m_nameTxt:setString(self.m_info.name)

    local desc = self.ctrl:getPrayName(self.m_info.type)
    local color =  getRGBByQuality(atoi(self.m_info.color) + 1)
    self.ui.m_descTxt:setColor(color)

    local descStr = getLang(desc)
    if self.m_info.taskId  then
        local allianceBoxColor = CCCommonUtilsForLua:getPropById(self.m_info.taskId, "color")
       
        self.ui.m_descTxt:setColor(self.ctrl:getAllianceBoxColor(tonumber(allianceBoxColor)))    
        self.ui.m_descTxt:setString(descStr)   
    end
   
    self.ui.m_descTxt1:setString("")
    if self.m_info.multiple  and tonumber(self.m_info.multiple) > 1 then
        self.ui.m_descTxt1:setVisible(self.m_info.taskId ~= nil)
        if self.m_info.taskId then
            self.ui.m_descTxt1:setString(getLang("5602021", self.m_info.multiple))
             self.ui.m_descTxt1:setColor(color)          
            
             local x, y = self.ui.m_descTxt:getPosition()
             self.ui.m_descTxt1:setPosition(cc.p(x + self.ui.m_descTxt:getContentSize().width,y))

        else
            descStr = descStr .. " " .. getLang("5602021", self.m_info.multiple)
            self.ui.m_descTxt:setString(descStr)
        end
        
    end
    self.ui.m_descTxt:setString(descStr)

    if self.m_info.fortune then
        local size = self.ui.m_nameTxt:getContentSize()
        local x, y = self.ui.m_nameTxt:getPosition()

        local fortuneName = self.ctrl:getFortuneProp(self.m_info.fortune, "name")
        local fortuneColor = getRGBByQuality(atoi(self.m_info.fortune) + 1)

        self.ui.m_fortuneTxt:setString(getLang(fortuneName))
        self.ui.m_fortuneTxt:setColor(fortuneColor)
        self.ui.m_fortuneTxt:setVisible(true)
        self.ui.m_fortuneTxt:setPosition(x + size.width + 10, y)
    else
        self.ui.m_fortuneTxt:setVisible(false)
    end

    local proText = self.m_info.bePrayCount .. "/" .. self.m_info.maxCount
    self.ui.m_progressTxt:setString(getLang("5602026", proText))
    
    local pro = atoi(self.m_info.bePrayCount) / atoi(self.m_info.maxCount)
    pro = pro < 1 and pro or 1
    self.ui.m_progressBar:setScaleX(pro)

    if self.m_new_fortune_view then
        if atoi(self.m_info.bePrayCount) < atoi(self.m_info.maxCount) then
            -- 已达最大品质，无法再进行祝福
            if atoi(self.m_info.color) >= atoi(self.ctrl.maxColor) then
                self.ui.m_prayBtn:setEnabled(false)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_prayBtn, getLang("666505")) -- 666505=已达最大品质
            else
                self.ui.m_prayBtn:setEnabled(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_prayBtn, getLang("5602028")) -- 5602028=祝福
            end
        else
            self.ui.m_prayBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_prayBtn, getLang("5602027")) -- 5602027=次數已滿
        end
    else
        if atoi(self.m_info.bePrayCount) < atoi(self.m_info.maxCount) then
            self.ui.m_prayBtn:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_prayBtn, getLang("5602028"))
        else
            self.ui.m_prayBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_prayBtn, getLang("5602027"))
        end
    end

    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if self.m_info.uid == uid then
        self.ui.m_prayBtn:setVisible(true)
        self.ui.m_prayBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_prayBtn, getLang("106228"))
    else
        self.ui.m_prayBtn:setVisible(true)
    end

    --蓝色以上运势并且不是自己 显示求祝福按钮
    if atoi(self.m_info.fortune) > 2 and self.m_info.uid ~= uid then 
        self.ui.m_prayBtn:setPositionY(94)
        self.ui.m_askHelpBtn:setVisible(true)
    else
        if self.m_info.type == "1" and self.m_info.uid == uid and self.m_new_fortune_view then
            self.ui.m_prayBtn:setPositionY(94)
            self.ui.m_askHelpBtn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_askHelpBtn, getLang("681020")) -- 681020=邀请祝福
        else
            self.ui.m_prayBtn:setPositionY(65)
            self.ui.m_askHelpBtn:setVisible(false)
        end
    end

    self.ui.m_prayBtn:setSwallowsTouches(false)
    self.ui.m_askHelpBtn:setSwallowsTouches(false)
end

function FortuneMainCell:onClickPray()
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if self.m_info.uid == uid then
        self.ctrl:jumpToTarget(self.m_info.type)
    else
        local passer = CCDictionary:create()
        passer:setObject(CCString:create(tostring(self.m_info.type)), "type")
        passer:setObject(CCString:create(tostring(self.m_info.uid)), "uid")
        
        if self.m_info.type == "1" then
            passer:setObject(CCString:create(tostring(self.m_info.subType)), "subType")
        end 
        CCSafeNotificationCenter:postNotification("FortuneMainView:pray4Other", passer)
        SoundController:call("playEffects", Music_Sfx_click_button)
    end
end

function FortuneMainCell:onClickAskHep()
    if self.m_new_fortune_view then
        local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
        if self.m_info.uid == uid then
            if self.m_info.type == "1" then
                if self.m_info.taskId then
                    local nameDialog = CCCommonUtilsForLua:getPropById(self.m_info.taskId, "name")
                    local allianceBoxColor = CCCommonUtilsForLua:getPropById(self.m_info.taskId, "color")
                    local color = "#"..self.ctrl:getAllianceBoxHexColor(tonumber(allianceBoxColor))
                    self.ctrl:sendChatMessage(self.m_info.subType, getLang(nameDialog), color)
                end
            end
        else
            self.ctrl:notifyChatAskHelp(self.m_info.name)
        end
    else
        self.ctrl:notifyChatAskHelp(self.m_info.name)
    end
end

return FortuneMainCell