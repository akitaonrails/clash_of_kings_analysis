local FeedBackCell = class("FeedBackCell",
    function()
        return cc.Layer:create()
    end
)
FeedBackCell.__index = FeedBackCell
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
function FeedBackCell:create(idx)
    local ret = FeedBackCell.new()
    Drequire("game.FeedBack.FeedBackCell_ui"):create(ret)
    ret:initInputNode()

    return ret
end

function FeedBackCell:initInputNode()
    local editSize = self.ui.m_inputNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "01_24.png")
    editpic:setContentSize(editSize)
    self.m_editBox = CCEditBox:create(editSize, editpic)
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    self.m_editBox:setText("0")
    self.m_editBox:setMaxLength(500)
    self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
    -- self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_inputNode:addChild(self.m_editBox)

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "ended" or tostring(pSender) == "return" then
            self:editBoxReturn(self.m_editBox)
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
end

function FeedBackCell:editBoxReturn(editBox)
    -- dump("editBoxReturn text is: "..editBox:getText())
    if self.m_info then
        local text = editBox:getText() or ""
        if self.m_info.answer ~= text then
            self.m_info.answer = text
            self.ui.m_answerLabel:setString("A: "..self.m_info.answer)
            CCSafeNotificationCenter:postNotification("msg_feed_back_answer_update")
        end
    end
end

function FeedBackCell:refreshCell(info , idx)
	-- dump(info, "FeedBackCell:refreshCell is: ")
    self.m_info = info
    if info.cellType == 1 then
        self.ui.m_answerLabel:setVisible(false)
        self.ui.m_inputNode:setVisible(false)
        self.ui.m_dTitleLabel:setPositionY(5)
        self.ui.m_dTitleLabel:setString(getLang(info.quest))
    else
        self.ui.m_answerLabel:setVisible(true)
        self.ui.m_inputNode:setVisible(true)
        self.ui.m_dTitleLabel:setPositionY(info.titlePos)
        self.ui.m_dTitleLabel:setString("Q"..info.index..": "..getLang(info.quest))
        self.ui.m_answerLabel:setString("A: "..info.answer)
        self.m_editBox:setText(info.answer)
    end
end

function FeedBackCell:onEnter()
end

function FeedBackCell:onExit()
end

return FeedBackCell



