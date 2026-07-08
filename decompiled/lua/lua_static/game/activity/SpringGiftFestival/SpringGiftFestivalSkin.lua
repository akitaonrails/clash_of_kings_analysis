-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 外显返场
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local SpringGiftFestivalSkin = class("SpringGiftFestivalSkin", cc.Layer)

local NODE_NUM = 2
function SpringGiftFestivalSkin:ctor(params)
	local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalSkin.ccbi",0,viewSize,true,
    {'onClickBtnFaq'})
    self:initView(params)
end

function SpringGiftFestivalSkin:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalSkin:initView(params)
    self.m_data = params.data
    self:initTableView()
    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    self:updateView()
end

function SpringGiftFestivalSkin:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
end

function SpringGiftFestivalSkin:updateView(tbl)
    if tbl then
        self.m_data = tbl.faceGiftInfo
    end
    local giftInfo = self.m_data
    if not string.isNilOrEmpty(giftInfo) then
        local libaoTbl = string.splitNSep(giftInfo, '|;')
        local allRowData = {}
        local rowCount = math.ceil(#libaoTbl / NODE_NUM)
        for i = 1, rowCount do
            local startIdx = (i - 1) * NODE_NUM + 1
            local endIdx = i * NODE_NUM
            endIdx = endIdx > #libaoTbl and #libaoTbl or endIdx
            local rowData = table.sub(libaoTbl, startIdx, endIdx)
            table.insert(allRowData, rowData)
        end
        local offset = self.ui.m_contentTable:getContentOffset()
        self:setTableViewDataSource('m_contentTable', allRowData)
        if not self.m_hadInit then
            self.m_hadInit = true
        else
            self.ui.m_contentTable:setContentOffset(offset)
        end
    end
end

function SpringGiftFestivalSkin:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.SpringGiftFestival.SpringGiftFestivalSkinCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "SpringGiftFestivalSkinCell")
end

function SpringGiftFestivalSkin:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

return SpringGiftFestivalSkin