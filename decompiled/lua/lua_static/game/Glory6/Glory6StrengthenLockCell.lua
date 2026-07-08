local Glory6StrengthenLockCell = class("Glory6StrengthenLockCell", cc.TableViewCell)

function Glory6StrengthenLockCell:create()
    local cell = Glory6StrengthenLockCell.new()
    Drequire("game.Glory6.Glory6StrengthenLockCell_ui"):create(cell, 0)
    return cell
end

function Glory6StrengthenLockCell:refreshCell(data, idx)
    self.data = data
    
    if self.data.lockType == StrenLockType.building then
		local pic = CCLoadSprite:call("createSprite", "pic" .. self.data.id .. "_2.png")
		self.ui.m_picNode:addChild(pic)
		CCCommonUtilsForLua:setSpriteMaxSize(pic, 52, true)
    else 
        local pic = CCLoadSprite:call("createSprite", "science_icon.png")
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 52, true)
        self.ui.m_picNode:addChild(pic)
    end
    
    if self.data.lockType == StrenLockType.highTech then
        self.ui.m_lockTxt:setString(getLang("5000092", getLang(self.data.name)))
    elseif self.data.lockType == StrenLockType.normal_science then
        self.ui.m_lockTxt:setString(getLang("146511") .. self.data.name)
    elseif self.data.lockType == StrenLockType.civi_science then
        self.ui.m_lockTxt:setString(getLang("146511") .. self.data.name)
    elseif self.data.lockType == StrenLockType.building then
        self.ui.m_lockTxt:setString(getLang("5000091", self.data.lv))
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("103658"))
end

function Glory6StrengthenLockCell:onGotoBtnClick()
    --关闭自己
    if self.data.cb then self.data.cb() end
    
    if self.data.lockType == StrenLockType.highTech then
        if self:isHighTechUpgrading() then
            -- 102353=建筑升级中
            LuaController:flyHint("", "", getLang("102353"))
        else
            local HighTechBookView = require("game.HighTech.HighTechView")
            local view = HighTechBookView.create(self.data.bookId, self.data.chapterId)
            PopupViewController:call("addPopupInView", view)
        end
    elseif self.data.lockType == StrenLockType.normal_science then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("SciencePopupView"), "name")
        dict:setObject(CCString:create(self.data.id), "scienceId")
        LuaController:call("openPopViewInLua", dict)
    elseif self.data.lockType == StrenLockType.civi_science then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("ScienceRacePopupView"), "name")
        dict:setObject(CCString:create(self.data.id), "scienceId")
        LuaController:call("openPopViewInLua", dict)
    elseif self.data.lockType == StrenLockType.building then
        PopupViewController:call("forceClearAll", true)
        CCCommonUtilsForLua.jumpToTarget(1, self.data.id)
    end
end

function Glory6StrengthenLockCell:isHighTechUpgrading()
    local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
    for _, info in pairs(allQueuesInfos) do
        if info:getProperty("itemId") == FUN_BUILD_HIGHTECH then
            return true
        end
    end
    return false
end

return Glory6StrengthenLockCell