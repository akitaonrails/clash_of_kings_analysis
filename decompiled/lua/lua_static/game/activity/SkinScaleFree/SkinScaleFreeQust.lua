-- @Author:fenghaibin 
-- @Date: 2021-08-26
-- @Description: 免费装扮自定义活动 问卷

local SkinScaleFreeQust = class("SkinScaleFreeQust", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local OPTION_H = 70
local CELL_W = 640
local CELL_H = 105
function SkinScaleFreeQust:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SkinScaleFreeQust.ccbi",0,nil,true,
    {"onClickClose","onClickConfirm"})
	self:initView()
end

function SkinScaleFreeQust:initView()
    self.ui.m_confirmBtn:setEnabled(false)
    -- 9461706=提交
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang('9461706'))
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_confirmSpr, true)
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:initTableView()
    self.ui.m_contentTable:setBounceable(false)
    self.ui.m_contentTable:setTouchEnabled(false)

    self.m_optionTbl = {}
    self.m_selectEvent = utils.getEventClass():new()
    self.m_selectEvent:add(self.refreshSelect,self)

    self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function SkinScaleFreeQust:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    local notAnswer = data.canFAQ == '1' and string.isNilOrEmpty(data.faq)
    if notAnswer then
        self.ui.m_questionDes:setString(getLang('9461697'))
        local tmpData = luaXmlController:getGroupByKey("skin_scale_free_question")
        local questionData = {}
        for _, v in pairs(tmpData) do
            v.paView = self
            table.insert(questionData, v)
            table.insert(self.m_optionTbl,'')
        end
        table.sort(questionData, function(a,b)
            return atoi(a.id) < atoi(b.id)
        end)
        self.m_questionData = questionData
        self:setTableViewDataSource("m_contentTable", questionData)
    else
        self.ui.m_contentTable:setVisible(false)
        self.ui.m_confirmBtn:setVisible(false)
        self.ui.m_confirmSpr:setVisible(false)
        self.ui.m_questionDes:setVisible(false)
        local txtStr = string.isNilOrEmpty(data.faq) and getLang('5600250') or getLang('4249105')
        self.ui.m_endTxt:setString(txtStr) --4249105=已完成！
    end
end

function SkinScaleFreeQust:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SkinScaleFree.SkinScaleFreeMgr").getInstance()
    end
    return self.m_mgrIns
end

function SkinScaleFreeQust:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function SkinScaleFreeQust:onEnter()
    UIComponent:call("showPopupView", 1)
    self:updateTimer()
    local id = self:getMgrIns():getActId()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", id, "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "9461691"   --9461691=装扮自定义
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function SkinScaleFreeQust:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function SkinScaleFreeQust:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("671104") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function SkinScaleFreeQust:onClickClose()
    -- self.__close_by_btn__ = true
    PopupViewController:call("removePopupView", self)
end

function SkinScaleFreeQust:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.SkinScaleFree.SkinScaleFreeQustCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "SkinScaleFreeQustCell")
end

function SkinScaleFreeQust:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function SkinScaleFreeQust:cellSizeForTable(tab, idx)
    if table.isNilOrEmpty(self.m_questionData) then
        return CELL_W, CELL_H
    end
    local optStr = self.m_questionData[idx+1].options
    local optTbl = string.splitNSep(optStr, '|;')
    local optNum = optTbl and #optTbl or 0
    local height = CELL_H + OPTION_H * math.floor((optNum-1)/2)
    return CELL_W, height
end

function SkinScaleFreeQust:onClickConfirm(pSender)
    if utils.delayClickBtn(pSender,1) and self:checkAllSelcet() then
        return
    end

    local answerStr = ''
    for k,v in ipairs(self.m_optionTbl) do
        if k == 1 then
            answerStr = v
        else
            answerStr = table.concat({answerStr,',',v})
        end
    end
    -- cclog(answerStr)
    self:getMgrIns():reqGetAnswer(answerStr)
end

function SkinScaleFreeQust:refreshSelect(tbl)
    self.m_optionTbl[tbl[1]] = tbl[2]
    self.ui.m_confirmBtn:setEnabled(self:checkAllSelcet())
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_confirmSpr, not self:checkAllSelcet())
end

function SkinScaleFreeQust:checkAllSelcet()
    for k,v in ipairs(self.m_optionTbl) do
        if string.isNilOrEmpty(v) then
            return false
        end
    end
    return true
end

return SkinScaleFreeQust