-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 属性信息查看页
local ForeignCiviTechMoreInfo = class("ForeignCiviTechMoreInfo", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function ForeignCiviTechMoreInfo:ctor(scienceId)
    utils.getExtendClass( "Template_ui" ):create(self,"ForeignCiviTechMoreInfo.ccbi",0,nil,true,
    {'onCloseClick'})
    self:initView(scienceId)
    self:registerTouchFuncs()
end

function ForeignCiviTechMoreInfo:initView(scienceId)
    local data = ForeignCiviTechController:getScienceDataById(scienceId)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self.ui.m_titleText:setString(getLang(data:getName()))
    self:initTableView()
    self:refreshPage()
    self:updateView()
end

function ForeignCiviTechMoreInfo:refreshPage()
    local nodeBgTbl = {
        [0] = {
            {self.ui.m_buildBG, "ForeignCiviTechHolyLand_pop_BG.png"},
            {self.ui.m_topBg, "ForeignCiviTechHolyLand_zhubiaotikuang.png"},
        },
        [1] = {
            {self.ui.m_buildBG, "ForeignCiviTech_upBG.png"},
            {self.ui.m_topBg, "ForeignCiviTech_tittleBg2.png"},
        },
        [2] = {
            {self.ui.m_buildBG, "ForeignCiviTech_ytlds_BG2.png"},
            {self.ui.m_topBg, "ForeignCiviTech_ytlds_zhubiaotikuang.png"},
        },
        [3] = {
            {self.ui.m_buildBG, "aida_BG.png"},
            {self.ui.m_topBg, "aida_zhubiaotikuang.png"},
        },
        [4] = {
            {self.ui.m_buildBG, "ForeignCiviTechHolyLand_pop_BG.png"},
            {self.ui.m_topBg, "ForeignCiviTechHolyLand_zhubiaotikuang.png"},
        },
    }
    local civiType = atoi(self.m_data:getCiviType())
    local defalutValue = nodeBgTbl[1]
    local curTypeData = nodeBgTbl[civiType]
    if curTypeData then
        for k,v in ipairs(curTypeData) do
            utils.resetSpriteFrame(v[1], v[2], defalutValue[k][2] )
        end
    end
    
    self.ui.m_buildBG:setPreferredSize(cc.size(580, 780))
    self.ui.m_topBg:setPreferredSize(cc.size(571, 53))
end

function ForeignCiviTechMoreInfo:updateView()
    local cellData = {}
    local civiType = atoi(self.m_data:getCiviType())
    local allUpData = clone(self.m_data.lvDetailReference)
    table.insert(cellData,{tittle = 1,type = civiType, desTxt = getLang(self.m_data:getDesCription()), nameTxt = getLang(self.m_data:getName())})
    table.insert(cellData,{tittle = 2,type = civiType,desTxt = getLang(self.m_data:getDesCription()), nameTxt = getLang(self.m_data:getName())})
    for _,v in ipairs(allUpData) do
        table.insert(cellData,{tittle = 0, id = v})
    end
    self:setTableViewDataSource("m_contentTable", cellData)
end

function ForeignCiviTechMoreInfo:initTableView()
	TableViewSmoker:createView(self.ui, "m_contentTable", 
    "game.ForeignCiviTech.ForeignCiviTechMoreInfoCell", 
    cc.SCROLLVIEW_DIRECTION_VERTICAL, 6, "ForeignCiviTechMoreInfoCell")
end

function ForeignCiviTechMoreInfo:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function ForeignCiviTechMoreInfo:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_buildBG, x, y) then
        self.touchType = 1
    end
    return true
end

function ForeignCiviTechMoreInfo:onTouchMoved(x, y)
end

function ForeignCiviTechMoreInfo:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_buildBG, x, y)==false then
        self:closeSelf()
    end
end

function ForeignCiviTechMoreInfo:onCloseClick()
    self:closeSelf()
end

function ForeignCiviTechMoreInfo:closeSelf()
    PopupViewController:call("removePopupView", self)
end

return ForeignCiviTechMoreInfo