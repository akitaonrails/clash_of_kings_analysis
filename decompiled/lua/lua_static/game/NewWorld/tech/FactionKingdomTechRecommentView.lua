--纷争科技 推荐 界面

local FactionKingdomTechRecommentView = class("FactionKingdomTechRecommentView", function ()
	return PopupBaseView:create()
end)


function FactionKingdomTechRecommentView:create(viewData)
    -- dump(viewData)
    local view = FactionKingdomTechRecommentView.new()
    Drequire("game.NewWorld.tech.FactionKingdomTechRecommentView_ui"):create(view, 0)
    if view:initView(viewData) then
        return view
    end
    return false
end

function FactionKingdomTechRecommentView:initView(viewData)
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    self.ctl = require("game.NewWorld.tech.FactionKingdomTechController").getInstance()
    
    self.selectedNum = 0
    self.data = self.ctl:getTechDataForView()
    for _, v in pairs(self.data) do
        v.selectOwner = self
    end

    return true
end


function FactionKingdomTechRecommentView:onEnter()
    registerScriptObserver(self, self.updateRecNum, "FactionKingdomTech_Recomment_Change")
    self:setTitleName(getLang("52248153"))
    self.ui.m_des:setString( getLang("52248154") )
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_recBtn, getLang("52248152")) 
    local viewSize = self:getContentSize()
    self.ui.m_List:setViewSize(cc.size(viewSize.width, viewSize.height-285))
    self.ui:setTableViewDataSource("m_List", self.data)
    self:updateRecNum()
end

function FactionKingdomTechRecommentView:onExit()
    unregisterScriptObserver(self, "FactionKingdomTech_Recomment_Change")
end

function FactionKingdomTechRecommentView:updateRecNum()
    -- dump(self.ctl.kingRecMaxNum)
    local recMaxNum = self.ctl.kingRecMaxNum

    -- dump(self.data)

    for _, v in pairs(self.data) do
        if v.isRecommend == 1 then 
            recMaxNum = recMaxNum - 1
        end
    end
    -- dump(self.ctl.kingRecMaxNum)
    self.selectedNum = recMaxNum
    self.ui.m_recNum:setString(getLang("52248155", recMaxNum))
end

function FactionKingdomTechRecommentView:onRecBtnClick()
    local str = ""
    for _, v in pairs(self.data) do
        str = str .. v.scienceId .. ";" .. v.isRecommend .. "|"
    end

    -- dump(str)
    self.ctl:reqRecomment(str)
    PopupViewController:call("goBackPopupView")
end

return FactionKingdomTechRecommentView