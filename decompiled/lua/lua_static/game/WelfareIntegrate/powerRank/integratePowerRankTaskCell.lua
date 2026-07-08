--[[ 
    傲视群雄-新服战力排行榜活动任务单元格
    2019.8.8   Awen
 ]]
local integratePowerRankTaskCell = class("integratePowerRankTaskCell", function() return cc.Layer:create() end)

function integratePowerRankTaskCell:create(idx)
    local ret = integratePowerRankTaskCell.new()
    Drequire("game.WelfareIntegrate.powerRank.integratePowerRankTaskCell_ui"):create(ret)
    return ret
end

function integratePowerRankTaskCell:refreshCell(info, idx)
    -- dump(info, "integratePowerRankTaskCell:refreshCell is: ")
    -- 图标
    local _icon = CCLoadSprite:call("getSF", info.icon..".png")
    if _icon then
        self.ui.m_sprIcon:setSpriteFrame(_icon)
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_sprIcon, 35)
    end
    
    -- 标题
    self.ui.m_labelTitle:setString(getLang(info.title))
    
    -- 进度
    self.ui.m_labelProcess:setString(getLang("663510", string.format("%d%%", math.min(math.floor(info.now * 100 / info.max), 100))))    --663510=进度:{0}

    -- 宝箱
    local _view = Drequire("game.CommonPopup.CommonProgressView").create(info.boxs, 600)
    if _view then
        self.ui.m_nodeBox:removeAllChildren()
        self.ui.m_nodeBox:addChild(_view)
    end
end

function integratePowerRankTaskCell:update()
    
end

function integratePowerRankTaskCell:onEnter()
    registerScriptObserver(self, self.update, "integratePowerRankTaskCell:update")
end

function integratePowerRankTaskCell:onExit()
    unregisterScriptObserver(self, "integratePowerRankTaskCell:update")
end

return integratePowerRankTaskCell