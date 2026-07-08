--[[
    FreyrShipView
    神器活动 - 弗雷的神船
]]

local FreyrShipController = require("game.WelfareIntegrate.FreyrShip.FreyrShipController")

local FreyrShipView = class("FreyrShipView", cc.Layer, utils.getAutoManageClass())

function FreyrShipView:create(viewSize)
    local view = FreyrShipView.new()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    Drequire("game.WelfareIntegrate.FreyrShip.FreyrShipView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function FreyrShipView:initView(viewSize)
    local desc = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", "57590", "para2")
    self.ui.m_descLabel:setString(getLang(desc))

    local pic = CCLoadSprite:call("createSprite", "fulei_icon.png")
    self.ui.m_iconBoxNode:addChild(pic)
    self:initParticles()
    -- self.ui.m_tableView:setBounceable(false)
    return true
end

function FreyrShipView:initParticles()
    --粒子效果
    local tblParticle = {
            {"m_nodePar1","shenqi_1",0,0},{"m_nodePar2","shenqi_2",0,0}
        }
    for _,parInfo in pairs(tblParticle) do 
        self.ui[parInfo[1]]:removeAllChildren()
    end

    for _,parInfo in pairs(tblParticle) do 
        local particle = ParticleController:call("createParticle", parInfo[2])
        if particle then
            self.ui[parInfo[1]]:addChild(particle)
            particle:setContentSize(99999,99999)
            particle:setPosition(parInfo[3],parInfo[4])
        end
    end
end

function FreyrShipView:onEnter()
    registerScriptObserver(self, self.updateView, "FreyrShipView:updateView")
    FreyrShipController.getInstance():sendGetViewCmd()
end

function FreyrShipView:updateView()
    local data = FreyrShipController.getInstance():getMissions()
    local taskList = {}
    for key, mission in pairs(data) do
        if mission and mission.config then
            table.insert(taskList, mission)
        end
    end
    table.sort(taskList, function (task1, task2)
        return tonumber(task1.id) < tonumber(task2.id)
    end)

    self.ui:setTableViewDataSource("m_tableView", taskList)
end

function FreyrShipView:onClickBtnInfo()
    local params = {}
    params.title = getLang("165832") -- 165832=详情
    params.info = getLang("683019") -- 683019=获得神船后，还可以在“神器”中，对其进行升级和进阶，获得更高的增益。
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function FreyrShipView:onClickBtnDesc()

end

function FreyrShipView:onClickBtnCrown()
    local view = Drequire("game.crown.CrownTopView"):create()
    PopupViewController:addPopupInView(view)
end

function FreyrShipView:onExit()
    unregisterScriptObserver(self, "FreyrShipView:updateView")
end


return FreyrShipView
