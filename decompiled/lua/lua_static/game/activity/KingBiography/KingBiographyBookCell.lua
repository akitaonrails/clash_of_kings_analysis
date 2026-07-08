local KingBiographyBookCell =
    class(
    "KingBiographyBookCell",
    function()
        return cc.Layer:create()
    end
)

function KingBiographyBookCell:create()
    local cell = KingBiographyBookCell.new()
    Drequire("game.activity.KingBiography.KingBiographyBookCell_ui"):create(cell, 0)
    cell:initView()
    return cell
end

function KingBiographyBookCell:initView()
    self.ui.m_pControlButton1111:setSwallowsTouches(false)
    self.ui.m_pControlButton1112:setSwallowsTouches(false)
    self.ui.m_pControlButton1113:setSwallowsTouches(false)
    self.ui.m_pControlButton1114:setSwallowsTouches(false)
    self.ui.m_pControlButton1115:setSwallowsTouches(false)

    registerNodeEventHandler(self)
end

function KingBiographyBookCell:upgradeCardBack(dict)
    local tbl = dictToLuaTable(dict)
    if tbl and tonumber(tbl.bookType) == tonumber(self.bookType) then
        self:refreshView()
    end
end

function KingBiographyBookCell:refreshRedPoint(params)
    local bookType = params:getCString()
    if tonumber(bookType) == tonumber(self.bookType) then
        self:refreshView()
    end
end

function KingBiographyBookCell:onEnter()
    registerScriptObserver(self, self.upgradeCardBack, "KingBiography:upgradeCard")
    registerScriptObserver(self, self.refreshRedPoint, "KingBiography:refreshRedPoint")
    registerScriptObserver(self, self.onChooseFirstCard, "Msg_x_kingdom_biography_first_card")
end

function KingBiographyBookCell:onExit()
    unregisterScriptObserver(self, "KingBiography:upgradeCard")
    unregisterScriptObserver(self, "KingBiography:refreshRedPoint")
    unregisterScriptObserver(self, "Msg_x_kingdom_biography_first_card")
end

function KingBiographyBookCell:onCleanup()
    unregisterScriptObserver(self, "KingBiography:upgradeCard")
    unregisterScriptObserver(self, "KingBiography:refreshRedPoint")
    unregisterScriptObserver(self, "Msg_x_kingdom_biography_first_card")
end

function KingBiographyBookCell:refreshCell(info, idx)
    self.ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
    self.info = info
    self.cellIdx = idx
    self:refreshView()
    self:updateGuideNode()
end

--[[ 卡牌列表首行、第一个卡位（cards[1]）；三列用 m_pControlButton1111，两列用 m_pControlButton1114 ]]
function KingBiographyBookCell:isFirstCardGuideRow()
    if self.cellIdx ~= 0 then
        return false
    end
    local info = self.info
    return info ~= nil and info.cards ~= nil and info.cards[1] ~= nil
end

function KingBiographyBookCell:getFirstCardSlotIndex()
    return 1
end

function KingBiographyBookCell:getFirstCardGuideButton()
    if not self:isFirstCardGuideRow() then
        return nil
    end
    if self.info.type == 1 then
        return self.ui.m_pControlButton1111
    end
    return self.ui.m_pControlButton1114
end

function KingBiographyBookCell:updateGuideNode()
    local btn = self:getFirstCardGuideButton()
    if btn and not tolua.isnull(btn) then
        LuaScriptGuideController:getInstance():addUI("kingdom_biography_first_card", btn)
    end
end

--[[ 引导脚本 PublishC：Msg_x_kingdom_biography_first_card ]]
function KingBiographyBookCell:onChooseFirstCard()
    if not self:isFirstCardGuideRow() then
        return
    end
    self:doOpenCard(self:getFirstCardSlotIndex())
end

function KingBiographyBookCell:refreshView()
    self.ui.m_threeBookNode:setVisible(false)
    self.ui.m_twoBookNode:setVisible(false)

    local info = self.info
    if not info or not info.cards or #info.cards == 0 then
        return
    end
    local type = info.type
    if type == 1 then
        self.ui.m_threeBookNode:setVisible(true)
        for i = 1, 3 do
            if info.cards[i] then
                self.ui["m_bookNode" .. i]:setVisible(true)
                self:refreshOneOfLine(info.cards[i], i)
            else
                self.ui["m_bookNode" .. i]:setVisible(false)
            end
        end
    else
        self.ui.m_twoBookNode:setVisible(true)
        for i = 1, 2 do
            if info.cards[i] then
                self.ui["m_bookNode" .. (i+3)]:setVisible(true)
                self:refreshOneOfLine(info.cards[i], i + 3)
            else
                self.ui["m_bookNode" .. (i+3)]:setVisible(false)
            end
        end
    end
end

function KingBiographyBookCell:refreshOneOfLine(info, i)
    local bookType = info.bookType
    local cardIndex = info.cardIndex
    self.bookType = bookType

    local detail = self.ctl:getCardDetail(bookType, cardIndex)
    if not detail then
        return
    end
    local pic = detail.xml and detail.xml.pic or "Icon_biography_card_10kings"
    self.ui["m_bookBgSp" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", pic .. ".png"))

    local lv = detail.data and detail.data.config and detail.data.config.level or 0
    if self.ctl:checkLevelOptiOpen() then
        self.ui["m_numOrderLabel" .. i]:setString("NO." .. atoi(detail.data.order))
    else
        self.ui["m_numOrderLabel" .. i]:setString("NO." .. detail.data.index)
    end
    self.ui["m_bookLvLabel" .. i]:setString("Lv." .. lv)
    local isMaxLv = not (detail.data and detail.data.next_config)
    self.ui["m_bookLvLabel" .. i]:setVisible(not isMaxLv)
    self.ui["m_bookMaxlvSp" .. i]:setVisible(isMaxLv)

    local offset = (detail.xml and detail.xml.name_offset ~= "" and detail.xml.name_offset or "0,0"):split(",")
    if #offset ~= 2 then
        offset[1] = 0
        offset[2] = 0
    end
    self.ui["m_nameOffsetNode"..i]:setPosition(ccp(tonumber(offset[1]), tonumber(offset[2])))

    if detail.data and detail.data.card_info then
        if tonumber(detail.data.card_info.type) == 1 
            and detail.data.card_info.u_info then
            local u_info = detail.data.card_info.u_info
            local sid = detail.data.card_info.sid or 0
            local str = u_info.name
            if u_info.abbr and u_info.abbr ~= "" then
                str = "(" .. u_info.abbr .. ") " .. str
            end
            -- self.ui["m_playerNameLabel" .. i]:setDimensions(140, 0)
            self.ui["m_playerNameLabel" .. i]:setString(str)
            self.ui["m_kingdomLabel" .. i]:setString(getLang("105300") .. ":" .. sid)

            self.ui["m_headNode" .. i]:removeAllChildren()
            local pic = u_info.pic
            if not pic or pic == "0" then
                pic = "g044.png"
            else
                pic = pic .. ".png"
            end
            local head = CCLoadSprite:call("createSprite", pic)
            -- head:setScale(0.5)
            CCCommonUtilsForLua:call("setSpriteMaxSize", head, 75, true)
            self.ui["m_headNode" .. i]:addChild(head)
            local picVer = tonumber(u_info.picVer or 0)
            local uid = u_info.uid
            local m_headImgNode = HFHeadImgNode:call("create")
            if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
                m_headImgNode:call(
                    "initHeadImgUrl2",
                    self.ui["m_headNode" .. i],
                    CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
                    1.0,
                    75,
                    true
                )
            end
        else
            self.ui["m_kingdomLabel" .. i]:setString("")
            self.ui["m_headNode" .. i]:removeAllChildren()
            local str = detail.xml and detail.xml.card_name or ""
            if str ~= "" then
                str = getLang(str)
            end
            self.ui["m_playerNameLabel" .. i]:setString(str)
        end
    end

    local rpCount = self.ctl:getCardRedPointCount(bookType, cardIndex)
    self.ui["m_redDotNode" .. i]:setVisible(rpCount > 0)
    self.ui["m_redDotNode" .. i]:setScale(1.2)
    self.ui["m_redDotNode" .. i]:setPosition(ccp(70, 110))
end

function KingBiographyBookCell:onClickBook1()
    self:doOpenCard(1)
end

function KingBiographyBookCell:onClickBook2()
    self:doOpenCard(2)
end

function KingBiographyBookCell:onClickBook3()
    self:doOpenCard(3)
end

function KingBiographyBookCell:onClickBook4()
    self:doOpenCard(1)
end

function KingBiographyBookCell:onClickBook5()
    self:doOpenCard(2)
end

function KingBiographyBookCell:doOpenCard(idx)
    if self.info and self.info.cards and self.info.cards[idx] then
        local bookType, cardIndex = self:getTypeAndIndex(idx)
        local view = Drequire("game.activity.KingBiography.KingBiographyUpgradeCardView"):create(bookType, cardIndex)
        PopupViewController:call("addPopupView", view)
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
end

function KingBiographyBookCell:getTypeAndIndex(idx)
    local bookType = tonumber(self.info.cards[idx].bookType)
    local cardIndex = tonumber(self.info.cards[idx].cardIndex)
    return bookType, cardIndex
end

return KingBiographyBookCell
