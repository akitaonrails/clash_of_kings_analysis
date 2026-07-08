local FactionKingdomDeclareSelectView = class("FactionKingdomDeclareSelectView",
    function()
        return PopupBaseView:create()
    end
)
FactionKingdomDeclareSelectView.__index = FactionKingdomDeclareSelectView

function FactionKingdomDeclareSelectView:create(param)
    local view = FactionKingdomDeclareSelectView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FactionKingdomDeclareSelectView.ccbi", 0, nil,true,{
		"onClickCloseBtn", "onClickConfirm"}
	)
    -- Drequire("commonView.FactionKingdomDeclareSelectView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function FactionKingdomDeclareSelectView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_infoList", 
    "game.NewWorld.kingdomInfo.FactionKingdomDeclareSelectNewCell", 
    1, 5, "FactionKingdomDeclareSelectNewCell")
end

function FactionKingdomDeclareSelectView:initView(param)
    registerTouchHandler(self)
    self:initTableViewByOwner()
    self.ui.m_kingdomLbl:setString(getLang("623428"))
    self.ui.m_scoreLbl:setString(getLang("671968"))
    self.ui.m_signLbl:setString(getLang("671993"))

    self.ui.m_buffLbl:setString(getLang("52248265"))
    self.ui.m_titleName:setString(getLang("671992"))
    self.m_fightMaxTips = getLang("671995")..param.matchLeaderObj.fightMax
    self.ui.m_tipNumLbl:setString(self.m_fightMaxTips)

    
    
    self.m_fightMax = tonumber(param.matchLeaderObj.fightMax)
    self.m_beKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("confirm"))
    if not self.m_beKing then       
        self.ui.m_tipNotKing:setString(getLang('52248045'))    --52248045=仅国王可以选择宣战王国
    end
    
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    gNotifierCenter:listen(self.m_ctrl.m_refreshDeclareInfoKey, self.refreshView, self)
    self.m_ctrl:reqSerMatchLeaderChooseInfo()
    return true
end


function FactionKingdomDeclareSelectView:onEnter()
    -- 获取数据
end

function FactionKingdomDeclareSelectView:onExit()
end

function FactionKingdomDeclareSelectView:onCleanup()
	-- dump("VampireMainView:onCleanup `~~~~~~~~")
	gNotifierCenter:ignoreScope(self)
end

function FactionKingdomDeclareSelectView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bgNode, x, y) then
        self.touchType = 1
    end
    return true
end

function FactionKingdomDeclareSelectView:onTouchMoved(x, y)

end

function FactionKingdomDeclareSelectView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bgNode, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function FactionKingdomDeclareSelectView:onClickCloseBtn()
    PopupViewController:call("removeLastPopupView")
end

function FactionKingdomDeclareSelectView:onClickConfirm()
    if self.m_beKing then
        local checkModify = #self.m_cellList ~= #self.m_oriList
        if not checkModify then
            for k,v in ipairs(self.m_oriList) do
                if v.beSelect ~= self.m_cellList[k].beSelect then
                    checkModify = true
                    break
                end
            end
        end
        if checkModify then
            local pArr = CCArray:create()
            for i, _info in pairs(self.m_cellList) do
                if _info.beSelect then
                    pArr:addObject(CCInteger:create(tonumber(_info.data.serverId)))
                end
            end
            self.m_ctrl:reqSerMatchLeaderChoose(pArr)
        end
    end
    PopupViewController:call("removeLastPopupView")
end

function FactionKingdomDeclareSelectView:refreshView()
    self.m_data = self.m_ctrl:getFactionKingdomInfoData()
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local matchLeaderObj = self.m_data.matchLeaderObj
    self.curSelectNum = 0
    local list = {}
    self.m_fightInfoArr = matchLeaderObj.fightInfoArr
    for i, _info in pairs(matchLeaderObj.fightInfoArr) do
        list[#list + 1] = {
            index = i,
            data = _info,
            beSelect = true,
            beKing = self.m_beKing
        }
    end
    self.curSelectNum = #matchLeaderObj.fightInfoArr

    for i, _info in pairs(matchLeaderObj.declareInfoArr) do
        list[#list + 1] = {
            index = i,
            data = _info,
            beSelect = false,
            beKing = self.m_beKing
        }
    end

    self.ui.m_tipNumLbl:setString(getLang("671995")..tostring(self.m_fightMax - self.curSelectNum))

    table.sort(list, function(a,b)
        if a.beSelect ~= b.beSelect then
            return a.beSelect
        else
            return atoi(a.data.serverId) < atoi(b.data.serverId)
        end
    end)

    self.m_oriList = clone(list)
    self.m_cellList = list
    self.ui:setTableViewDataSource("m_infoList", self.m_cellList)
end

function FactionKingdomDeclareSelectView:tableCellTouched(tab, cell)
    if not self.m_beKing then
        return 
    end
	if cell then
		local info = cell:getCellInfo()
        if info.beSelect then
            info.beSelect = false
            self.curSelectNum = self.curSelectNum - 1
        else
            if self.curSelectNum >= self.m_fightMax then
                local tips = getLang("671991")..tostring(self.m_fightMax)
                CCCommonUtilsForLua:call("flyHint", "", "", tips)
                return
            end
            info.beSelect = true
            self.curSelectNum = self.curSelectNum + 1
        end
        self.ui.m_tipNumLbl:setString(getLang("671995")..tostring(self.m_fightMax - self.curSelectNum))
        cell:resetSelectSign()
        return
	end
end

return FactionKingdomDeclareSelectView



