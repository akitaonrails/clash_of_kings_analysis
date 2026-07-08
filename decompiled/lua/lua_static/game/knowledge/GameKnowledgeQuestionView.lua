-- 答题活动 题目界面，包括出题和答题
local GameKnowledgeQuestionView = class("GameKnowledgeQuestionView",
	function()
		return PopupBaseView:create()
	end
)
GameKnowledgeQuestionView.__index = GameKnowledgeQuestionView

local answerStr = {'A', 'B'}

function GameKnowledgeQuestionView:create(type)
    CCLoadSprite:call("loadDynamicResourceByName", "GameKnowledge_face")
    local view = GameKnowledgeQuestionView.new()
	Drequire("game.knowledge.GameKnowledgeQuestionView_ui"):create(view, 0)
	if view:initView(type) then
		return view
	else
		return nil
	end
end

function GameKnowledgeQuestionView:initView(type)
    CCLoadSprite:doResourceByCommonIndex(205, true)
    self.gkCtrl = require("game.knowledge.GameKnowledgeController").getInstance()
    self.type = type -- type == 1 出题， type == 2 答题
    self.ui.m_nodeMake:setVisible(self.type == 1)
    self.ui.m_nodeAnswer:setVisible(self.type == 2)
    self.selectIndex = 1
    if self.type == 1 then
        self:setMakeView()
    else
        self:sendCmdBeginAnswer()
    end
	return true
end

function GameKnowledgeQuestionView:sendCmdBeginAnswer()
    utils.requestServer('study_plan.beginAnswer', nil, nil, function ( tbl )
        -- dump(tbl, "study_plan.beginAnswer", 10)
        self:setAnswerView(tbl)
    end )
end

function GameKnowledgeQuestionView:setMakeView()
    self.ui.m_lblTitle:setString(getLang("52034888"))
    self.ui.m_lblSubTitle:setString(getLang("52034888"))
    self.ui.m_lblQ1:setString(answerStr[1])
    self.ui.m_lblQ2:setString(answerStr[2])
    self.ui.m_lblQA1:setString(answerStr[1])
    self.ui.m_lblQA2:setString(answerStr[2])
    self.ui["m_nodeQA1"]:setVisible(false)
    self.ui["m_nodeQA2"]:setVisible(false)
    self.ui.m_btnMake:setEnabled(true)
    self:createInputField()
    self.m_editBox1 = self.gkCtrl:initEditBox(self.ui.m_layerQ1Content, 3, 100)
    self.m_editBox2 = self.gkCtrl:initEditBox(self.ui.m_layerQ2Content, 3, 100)
    self.correctAnswer = ""
end

function GameKnowledgeQuestionView:setAnswerView(tbl)
    self.ui.m_btnNext:setVisible(false)
    self.ui.m_btnBeginAnswer:setVisible(true)
    self.ui.m_btnBeginAnswer:setEnabled(true)
    self.ui["m_nodeAA1"]:setVisible(false)
    self.ui["m_nodeAA2"]:setVisible(false)
    self.ui.m_sprYes1:setVisible(false)
    self.ui.m_sprYes2:setVisible(false)
    self.ui.m_sprNo1:setVisible(false)
    self.ui.m_sprNo2:setVisible(false)
    self.ui.m_lblTitle:setString(getLang("52034886"))
    self.ui.m_lblSubTitle:setString(getLang("52101085", tbl.questionIndex or 0))
    self.ui.m_lblA1:setString(answerStr[1])
    self.ui.m_lblA2:setString(answerStr[2])
    self.optionId = ""
    self.questionId = tbl.questionId
    local options = tbl.options or ""
    self.optionsArr = string.split(options, ";")
    self.questionType = atoi(tbl.type)
    self.ui.m_lblAn1:setString(getLang("52101084", tbl.questionIndex or 0, tbl.questionTotalNum or 0))
    if string.isNilOrEmpty(tbl.titleFill) then
        self.ui.m_lblAn2:setString(getLang(self.questionId))
    else
        local titleFillArr = string.split(tbl.titleFill, ";")
        local titleFillArrLang = {}
        for k, v in ipairs(titleFillArr) do
            local la = getLang(v)
            table.insert(titleFillArrLang, #titleFillArrLang+1, la)
        end
        self.ui.m_lblAn2:setString(getLang(self.questionId, titleFillArrLang[1], titleFillArrLang[2], titleFillArrLang[3]))
    end
    
    self.ui.m_lblAn3:setString(getLang("52101086", string.format("%s#%s", tbl.providerName or "", tbl.providerServer or "")))
    self.ui.m_lblAA1:setString(getLang(self.optionsArr[1]))
    self.ui.m_lblAA2:setString(getLang(self.optionsArr[2]))

    if self.questionType == 1 then -- 有图的问题
        self.ui.m_nodePic:setVisible(true)
    else
        self.ui.m_nodePic:setVisible(false)
    end
end

function GameKnowledgeQuestionView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function GameKnowledgeQuestionView:onTipBtnClick()
	LuaController:call("showFAQ", "45317")
end

function GameKnowledgeQuestionView:createInputField()
    self.ui.m_layerQuestionContent:removeAllChildren()
    local inputFieldSize = self.ui.m_layerQuestionContent:getContentSize()
    self.m_inputField = InputFieldMultiLine:call("create", inputFieldSize, "GK_study_words_bg.png", 20)
    self.m_inputField:call("setAddH", 5)
    self.m_inputField:call("setMaxChars", 300)
    self.m_inputField:call("setLineNumber", 6)
    self.m_inputField:call("setFontColor", cc.c3b(0, 0, 0))
    self.m_inputField:call("setSwallowsTouches", true)
    self.m_inputField:call("setMoveFlag", true)
    self.m_inputField:call("setcalCharLen", true)
    self.m_inputField:call("setOnlySingleLine", true)
    self.m_inputField:call("setPlaceHolder", getLang("52101089")) 
    tolua.cast(self.m_inputField, "cc.Node"):setPosition(ccp(0, 0))
    tolua.cast(self.m_inputField, "cc.Node"):setAnchorPoint(ccp(0, 0))
    self.ui.m_layerQuestionContent:addChild(tolua.cast(self.m_inputField, "cc.Node"))
    self.inputFieldStr = ""
end

function GameKnowledgeQuestionView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function GameKnowledgeQuestionView:onExit()
    
end

function GameKnowledgeQuestionView:setMakeConfig(pSender, type)
    local tag = pSender:getTag()
    self.selectIndex = tag
    if type == 1 then
        self.correctAnswer = answerStr[tag]
        self.ui["m_nodeQA" .. tag]:setVisible(true)
        self.ui["m_nodeQA" .. (3-tag)]:setVisible(false)
    else
        self.optionId = self.optionsArr[tag]
        self.ui["m_nodeAA" .. tag]:setVisible(true)
        self.ui["m_nodeAA" .. (3-tag)]:setVisible(false)
    end
end

function GameKnowledgeQuestionView:onClickChooseMake(pSender, event)
    self:setMakeConfig(pSender, self.type)
end

function GameKnowledgeQuestionView:onClickMake(pSender, event)
    self.answerAStr = self.m_editBox1:getText()
    self.answerBStr = self.m_editBox2:getText()
    self.m_inputField = tolua.cast(self.m_inputField, "InputFieldMultiLine")
    self.inputFieldStr = self.m_inputField:call("getText")
    self.hideName = 0
    if not string.isNilOrEmpty(self.inputFieldStr) 
        and not string.isNilOrEmpty(self.answerAStr)
        and not string.isNilOrEmpty(self.answerBStr)
        and not string.isNilOrEmpty(self.correctAnswer) then
        utils.requestServer('study_plan.submitQuestion', 
        {{"title", CCString:create(self.inputFieldStr)}
        ,{"answerA", CCString:create(self.answerAStr)}
        ,{"answerB", CCString:create(self.answerBStr)}
        ,{"correctAnswer", CCString:create(self.correctAnswer)}
        ,{"hideName", CCInteger:create(self.hideName)}}, nil, function ( tbl )
                -- dump(tbl, "study_plan.submitQuestion", 10)
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
                self:setMakeView()
        end)
        self.ui.m_btnMake:setEnabled(false)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52101094"))
    end
end

function GameKnowledgeQuestionView:onClickChooseAnswer(pSender, event)
	self:setMakeConfig(pSender, self.type)
end

function GameKnowledgeQuestionView:onClickBeginAnswer(pSender, event)
	if not string.isNilOrEmpty(self.questionId) 
    and not string.isNilOrEmpty(self.optionId) then
        utils.requestServer('study_plan.answer', 
        {{"questionId", CCString:create(self.questionId)}
        ,{"optionId", CCString:create(self.optionId)}}, nil, function ( tbl )
                -- dump(tbl, "study_plan.answer", 10)
                self:afterAnswer(tbl)
        end)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52101095"))
    end
end

function GameKnowledgeQuestionView:onClickNext(pSender, event)
    self:sendCmdBeginAnswer()
end

function GameKnowledgeQuestionView:afterAnswer(tbl)
    self.ui.m_btnNext:setVisible(true)
    self.ui.m_btnBeginAnswer:setVisible(false)
    if atoi(tbl.result) == 1 then 
        self.ui["m_sprYes" .. self.selectIndex]:setVisible(true)
    else
        self.ui["m_sprNo" .. self.selectIndex]:setVisible(true)
    end
end

return GameKnowledgeQuestionView
