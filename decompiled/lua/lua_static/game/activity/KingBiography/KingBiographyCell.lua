local KingBiographyCell =
    class(
    "KingBiographyCell",
    function()
        return cc.Layer:create()
    end
)

function KingBiographyCell:create()
    local cell = KingBiographyCell.new()
    Drequire("game.activity.KingBiography.KingBiographyCell_ui"):create(cell, 0)
    cell:initView()
    return cell
end

local rowBookCount = 3
function KingBiographyCell:initView()
    --修改滑动问题
    for i = 1, rowBookCount do
        self.ui["m_pControlButton".. i]:setSwallowsTouches(false)
    end
    registerNodeEventHandler(self)
end

function KingBiographyCell:onEnter()
    self:refreshView()
end

function KingBiographyCell:refreshCell(info, idx)
    self.ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()

    self.info = info
    self.cellIdx = idx
    self:refreshView()
    self:updateGuideNode()
    self:updateGuideObserver()
end

function KingBiographyCell:updateGuideObserver()
    if self:isFirstBookGuideRow() then
        if not self.m_guideObserverRegistered then
            registerScriptObserver(self, self.onChooseFirstBook, "Msg_x_kingdom_biography_first_book")
            self.m_guideObserverRegistered = true
        end
    end
end

function KingBiographyCell:onCleanup()
    if self.m_guideObserverRegistered then
        unregisterScriptObserver(self, "Msg_x_kingdom_biography_first_book")
        self.m_guideObserverRegistered = false
    end
end

--[[
  书架列表首行、第一个书位（books[1] / m_pControlButton1）。
  列表行用 cellIdx==0；书位用 Lua 下标 1（非 cellIdx==1）。
]]
function KingBiographyCell:isFirstBookGuideRow()
    if self.cellIdx ~= 0 then
        return false
    end
    local info = self.info
    return info ~= nil and info.type == 2 and info.books ~= nil and info.books[1] ~= nil
end

function KingBiographyCell:getFirstBookSlotIndex()
    return 1
end

function KingBiographyCell:getFirstBookGuideButton()
    if not self:isFirstBookGuideRow() then
        return nil
    end
    return self.ui.m_pControlButton1
end

function KingBiographyCell:updateGuideNode()
    if not self:isFirstBookGuideRow() then
        return
    end
    local btn = self:getFirstBookGuideButton()
    if btn and not tolua.isnull(btn) then
        LuaScriptGuideController:getInstance():addUI("kingdom_biography_first_book", btn)
    end
end

--[[ 引导脚本 PublishC：Msg_x_kingdom_biography_first_book ]]
function KingBiographyCell:onChooseFirstBook()
    if not self:isFirstBookGuideRow() then
        return
    end
    self:doOpenBook(self:getFirstBookSlotIndex())
end

function KingBiographyCell:refreshView()
    self.ui.m_cellNode1:setVisible(false)
    self.ui.m_cellNode2:setVisible(false)

    local info = self.info
    if not info then
        return
    end
    local type = info.type
    local cellSize
    if type == 1 then
        self.ui.m_cellNode1:setVisible(true)
        cellSize = self.ui.m_cellNode1:getContentSize()
        self.ui.m_pLabelTTF94:setString(info.desc)
        self:addCandleAni()
    else
        self.ui.m_cellNode2:setVisible(true)
        cellSize = self.ui.m_cellNode2:getContentSize()

        if info.books and #info.books > 0 then
            for i = 1, rowBookCount do
                local bookType = info.books[i]
                if bookType then
                    self.ui["m_bookNode" .. i]:setVisible(true)
                    self:refreshOneOfLine(bookType, i)
                else
                    self.ui["m_bookNode" .. i]:setVisible(false)
                end
            end
            -- self.lightAniNum = #info.books
            -- self:onceAddLightAni()
        else
            for i = 1, rowBookCount do
                self.ui["m_bookNode" .. i]:setVisible(false)
            end
        end
    end
    self:setContentSize(cellSize)
end

function KingBiographyCell:refreshOneOfLine(bookType, i)
    local data1 = self.ctl:getBookDetail(bookType)
    if not data1.data then
        return
    end

    -- dump(data1, "KingBiographyCell:refreshOneOfLine")

    local pic = data1.xml and data1.xml.pic or "Icon_biography_book_10kings"
    self.ui["m_bookPic" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", pic .. ".png"))
    self.ui["m_bookNameLabel" .. i]:setString(getLang(data1.xml and data1.xml.name or ""))
    local total = tonumber(data1.data.total_level_all)
    if not total or total <= 0 then
        total = 1
    end
    local progress = (tonumber(data1.data.now_level_all) or 0) / total
    self.ui["m_progressPercentLabel" .. i]:setString("" .. string.format("%.f", progress * 100) .. "%")
    self.ui["m_progressPic" .. i]:setScaleX(progress)
    self.ui["m_bookMaxlvSp" .. i]:setVisible(tonumber(data1.data.now_level_all)==total)

    local rpCount = self.ctl:getBookRedPointCount(tonumber(bookType))
    self.ui["m_redDotNode" .. i]:setVisible(rpCount > 0)
    self.ui["m_redDotLabel" .. i]:setString("" .. rpCount)
    self.ui["m_redDotNode" .. i]:setScale(1.5)

    self:addLightAni(bookType, i)
end

function KingBiographyCell:onClickCell(pSender)
    local tag = pSender:getTag()
    self:doOpenBook(tag)
end

function KingBiographyCell:doOpenBook(idx)
    local type = self.info.books[idx]
    local view = Drequire("game.activity.KingBiography.KingBiographyBookView"):create(type)
    if view then
        PopupViewController:call("addPopupInView", view)
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
end

function KingBiographyCell:addCandleAni()
    self.ui.m_candleFireAniNode:removeAllChildren()
    -- local aniObj = Drequire("game.avatar.AvatarFaceShowView").new("king_biography_candle")
    local aniObj = AvatarController:getInstance():createNodeByAvatarConfig("king_biography_candle")
    self.ui.m_candleFireAniNode:addChild(aniObj)
end

function KingBiographyCell:addLightAni(bookType, i)
    local interval = 0

    local data1 = self.ctl:getBookDetail(bookType)
    local aniName = data1.xml and data1.xml.light_ani ~= "" and data1.xml.light_ani or "king_biography_book_light"
    local offset = (data1.xml and data1.xml.light_ani_offset ~= "" and data1.xml.light_ani_offset or "0,0"):split(",")
    if #offset ~= 2 then
        offset[1] = 0
        offset[2] = 0
    end

    local node = self.ui["m_bookLightAniNode" .. i]
    node:removeAllChildren()
    if interval == 0 then
        local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(aniName, tonumber(offset[0]), tonumber(offset[1]), true)
        if aniObj and aniObj.animationObj then
            node:addChild(aniObj)
        end
    else
        local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(aniName, tonumber(offset[0]), tonumber(offset[1]), false)
        if aniObj and aniObj.animationObj then
            node:addChild(aniObj)
            aniObj.animationObj:registerSpineEventHandler(
                function()
                    node:removeChild(aniObj)
    
                    local delayAction = cc.DelayTime:create(interval)
                    local restartAction =
                        cc.CallFunc:create(
                        function()
                            self:addLightAni(bookType, i)
                        end
                    )
                    node:runAction(cc.Sequence:create(delayAction, restartAction))
                end,
                spEventType.SP_ANIMATION_COMPLETE
            )
        end
    end
end

return KingBiographyCell
