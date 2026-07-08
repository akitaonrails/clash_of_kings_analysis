-- @Author: yanwei
-- @Date: 2021-07-21 14:06:15
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-21 14:06:15
-- 宠物升级界面cell
local NCPetUpGradeCell = class('NCPetUpGradeCell', cc.TableViewCell)

function NCPetUpGradeCell:create(petObj)
    local cell = NCPetUpGradeCell.new()
    CCBLoadFile('NCPetUpGradeCell', cell)
    cell:initCell(petObj)
    return cell
end

function NCPetUpGradeCell:initCell(petObj)
    -- init
    registerNodeEventHandler(self)
    self.control = NCPetController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.noticeCenter = self.control:getNoticeCenter()
    self.m_petObj = petObj
end

function NCPetUpGradeCell:refreshCell(info, idx)
    self.m_itemId = info
    self.m_idx = idx
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
    self.m_tinfo = tinfo
    if tinfo then
        self:onUpgrade()
        self.m_nodeIcon:removeAllChildren()
        CCCommonUtilsForLua:createGoodsIcon(self.m_itemId, self.m_nodeIcon, cc.size(90, 90))
    end
end

function NCPetUpGradeCell:reqUpgrade()
    -- 判断数量
    -- 9711429=道具不足
    if self.m_tinfo and self.m_tinfo:call('getCNT')<=0 then
        local goItemId = self.configModel:getUpPetGiftId() or ''
        local baseLibaoData = LiBaoController.getInstance():getGoldExchangeItemById(goItemId)
        if table.isNilOrEmpty(baseLibaoData) then
            LuaController:flyHint("", "", getLang("9711429"))
        else
            -- jump
            PopupViewController:call("removeAllPopupView")
            CCCommonUtilsForLua.jumpToTarget(116, goItemId)
        end
        return
    end
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqUpgrade(self.m_petObj.baseId, 1, self.m_itemId)
end

function NCPetUpGradeCell:onUpgrade()
    if self.m_tinfo then
        self.m_lblNum:setString('x'..self.m_tinfo:call('getCNT'))
    end
end

function NCPetUpGradeCell:onEnter()
    self.noticeCenter:listen(NightCityEvents.NightPetOnUpgrade, self.onUpgrade, self)
end

function NCPetUpGradeCell:onExit()
    self.noticeCenter:ignoreScope(self)
end

return NCPetUpGradeCell