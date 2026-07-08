local GodGiftHelpView = class("GodGiftHelpView", PopupBaseView)

function GodGiftHelpView:create(uid)
    local view = GodGiftHelpView.new(uid)
    Drequire("game.WelfareIntegrate.godGift.GodGiftHelpView_ui"):create(view, 1)
    if view:initView() then return view end
end

function GodGiftHelpView:ctor(uid)
    self.uid = uid
    self.ctrl = require("game.WelfareIntegrate.godGift.GodGiftController").getInstance()
end

function GodGiftHelpView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2.0)
    end

    self.ui.m_labelTitle:setString(getLang("681001"))
    self.ui.m_helpBtn:setVisible(false)
    self.ctrl:getOtherData(self.uid)
    return true
end

function GodGiftHelpView:update(dt)
    if not self.finishTime then return end

    local now = GlobalData:call("getTimeStamp")
    local remain = self.finishTime - now 
    remain = remain > 0 and format_time(remain) or getLang("681009")
    self.ui.m_finishTime:setString(getLang("681008") .. " " .. remain)
end

function GodGiftHelpView:updateView(param)
    if param then
        local data = dictToLuaTable(param)
        if data.finishTime then self.finishTime = atoi(data.finishTime) / 1000 end
        if data.item then self.itemId = atoi(data.item) end
        if data.num then self.itemNum = atoi(data.num) end
        if data.help then self.help = atoi(data.help) end
        if data.helpMax then self.helpMax = atoi(data.helpMax) end
        if data.history then self.history = data.history end

        self.ui.m_itemGetTitle:setString(getLang("681010") .. CC_CMDITOA(self.itemNum))
        
        local inviteExtern = self.ctrl:getInviteExtern(self.help)
        if inviteExtern > 0 then
            local size = self.ui.m_itemGetTitle:getContentSize()
            self.ui.m_itemGet2:setVisible(true)
            self.ui.m_itemGet2:setString("+" .. CC_CMDITOA(inviteExtern))

            local selfSize = self.ui.m_itemGet2:getContentSize()
            self.ui.m_itemGetTitle:setPositionX(-selfSize.width / 2)
            self.ui.m_itemGet2:setPositionX(size.width / 2 + 5 - selfSize.width / 2)
        else
            self.ui.m_itemGet2:setVisible(false)
        end

        self.ui.m_itemNode:removeAllChildren()
        
        local itemId = self.itemId
        LibaoCommonFunc.createDataItemTouchNode(
            {
                itemData = {
                                type = 0,
                                itemId = atoi(itemId),
                            },
                iconNode = self.ui.m_itemNode,
                iconSize = 94,
                beTouch = true,
            }
        )

        local iconBg = self.ui.m_itemNode:getChildByTag(GOODS_BG_TAG)
        if iconBg then
            local data = self.ctrl:getConfigData(itemId)
            local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(data.color))
            local spriteframe = CCLoadSprite:call("loadResource", bgPath)
            iconBg:setDisplayFrame(spriteframe)
        end

        local canHelp = true
        local btnTitle = getLang("681017")
        local mineUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
        if #self.history > 0 then
            for index, data in ipairs(self.history) do
                if self.ui["m_helpName" .. index] then
                    self.ui["m_helpName" .. index]:setString(data.name)
                end

                if data.uid == mineUid then 
                    canHelp = false 
                    btnTitle = getLang("681021")
                end

                if self.ui["m_helpNode" .. index] then
                    local picName = data.pic .. ".png"
                    local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
                    CCCommonUtilsForLua:setSpriteMaxSize(pic, 64)
                    self.ui["m_helpNode" .. index]:removeAllChildren()
                    self.ui["m_helpNode" .. index]:addChild(pic)
    
                    local picVer = atoi(data.picVer)
                    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
                        self.m_headImgNode = HFHeadImgNode:call("create")
                        self.m_headImgNode:call("initHeadImgUrl2", self.ui["m_helpNode" .. index], CCCommonUtilsForLua:call("getCustomPicUrl", data.uid, picVer), 1.0, 64, true)
                    end
                end
            end
        end

        local inViteStr = getLang("681019")
        inViteStr = inViteStr .. " "
        inViteStr = inViteStr .. tostring(self.help)
        inViteStr = inViteStr .. "/"
        inViteStr = inViteStr .. tostring(self.helpMax)
        self.ui.m_inviteTitle:setString(inViteStr)

        if self.help >= self.helpMax then canHelp = false end
        if self.uid == mineUid then canHelp = false end

        self.ui.m_helpBtn:setVisible(true)
        self.ui.m_helpBtn:setEnabled(canHelp)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_helpBtn, btnTitle)
    end
end

function GodGiftHelpView:onEnter()
    local function updatefunc (dt) self:update(dt) end
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
    registerScriptObserver(self, self.updateView, "GodGiftHelpView:updateView")
end

function GodGiftHelpView:onExit()
    unregisterScriptObserver(self, "GodGiftHelpView:updateView")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function GodGiftHelpView:onClickClose()
    self:call("closeSelf")
end

function GodGiftHelpView:onClickHelp()
    self.ctrl:helpOther(self.uid)
end

return GodGiftHelpView