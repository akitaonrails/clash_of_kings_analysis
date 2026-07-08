
local SkyCityScienceView = class("SkyCityScienceView",
function()
    return PopupBaseView:create()
end
)

function SkyCityScienceView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_science_face")
    local view = SkyCityScienceView.new()
    Drequire("game.SkyCity.Science.SkyCityScienceView_ui"):create(view, 1)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityScienceView:initView()
    self.ctl = require("game.SkyCity.Science.SkyCityScienceController").getInstance()
    -- self:setTitleName(getLang("672480"))
    self.ui.m_titleTxt:setString(getLang("672480"))
    local viewSize = self:getContentSize()
    self.ui.m_list:setViewSize(cc.size(620, viewSize.height-160))

    return true
end

function SkyCityScienceView:updateData(isInit)
    
    self.ui.m_honour:setString(getLang("52679936", CC_CMDITOA(SkyCityEntranceController:getPlayerInfo().skyCityHonor)))

    local callback = function(arr)
        if not tolua.isnull(self) then
            local rel = {}
            local num = 0
            for _, v in pairs(arr) do
                if tonumber(v.withHonor) > SkyCityEntranceController:getPlayerInfo().skyCityHonor then 
                    num = num + 1
                    if num <= 5 then 
                        table.insert(rel, v)
                    end
                else
                    table.insert(rel, v)
                end
            end
            local contentOffset = self.ui.m_list:getContentOffset()
            self.ui:setTableViewDataSource("m_list", rel)
            if not isInit then
                self.ui.m_list:setContentOffset(cc.p(0, contentOffset.y))
            end
        end
    end
    self.ctl:reqData(callback)
end

function SkyCityScienceView:onEnter()
    self:updateData(true)
    gNotifierCenter:listen("SkyCityUpdateList", self.updateData, self)
end

function SkyCityScienceView:onExit()
    -- dump("关闭界面")
    gNotifierCenter:ignore("SkyCityUpdateList", self.updateData, self)
end

function SkyCityScienceView:onTipBtnClick()
    local view = Drequire("game.SkyCity.Science.SkyCityScienceAllInfoView"):create()
    PopupViewController:addPopupView(view)
end

function SkyCityScienceView:onPopupReturnClick()
    PopupViewController:call("removePopupView", self)
end

return SkyCityScienceView