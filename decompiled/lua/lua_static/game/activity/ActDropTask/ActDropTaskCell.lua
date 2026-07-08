-- 周年庆掉落任务新兵种cell
local ActDropTaskCell = class("ActDropTaskCell", cc.TableViewCell)

function ActDropTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ActDropTaskCell.ccbi",0,nil,true,{'onClickGo'})
    self.ctrl = require("game.activity.ActDropTask.ActDropTaskController").getInstance()
    self:initCell()
end

function ActDropTaskCell:initCell()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("106228"))
end

function ActDropTaskCell:refreshCell(info, idx)
    self.m_data = info
    local desc = info.cfg and getLang(info.cfg.dialogId) or ""
    self.ui.m_lbDesc:setString(desc)
    local str = info.curNum
    if info.targetNum and (info.cfg and info.cfg.show_upperLimit ~= "0") then
        str = info.curNum.."/"..info.targetNum
    end
    self.ui.m_lbPro:setString(getLang("52666105",str))
    local icon = info.cfg and info.cfg.icon or ""
    local offsetX,offsetY = 0,0
    if string.find(icon, ",") then
        local vec = string.split(icon, ",")
        icon = vec[1]
        offsetX = tonumber(vec[2])
        offsetY = tonumber(vec[3])
    end
    local sf = CCLoadSprite:call("loadResource", icon..".png")
    if sf then self.ui.m_iconSpr:setSpriteFrame(sf) end
    local x,y = self.ui.m_iconSpr:getPosition()
    self.ui.m_iconSpr:setPosition(cc.p(x+offsetX,y+offsetY))
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSpr, 75, true)
end

function ActDropTaskCell:onClickGo()
    local cfg = self.m_data and self.m_data.cfg or nil
    if not cfg then return end
    local goType = cfg.task_go_type
    local goItemId = cfg.task_go
    if cfg.isJumpUI == "1" then
    else
        PopupViewController:call("removeAllPopupView")
    end
    CCCommonUtilsForLua.jumpToTarget(cfg.task_go_type, cfg.task_go)
    LogController:postEventLog("BI_ANNIVERSARYDROP_GO",{actId = cfg.activityId, uid = PlayerInfoController:getUid(), time=getTimeStamp(),task_go = cfg.task_go, task_go_type = cfg.task_go_type})
end

return ActDropTaskCell