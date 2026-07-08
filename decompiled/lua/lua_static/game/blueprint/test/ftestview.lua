


local ftestview = class("ftestview",PopupBaseView)


function ftestview:create()
    local view = ftestview.new()
    Drequire("game.blueprint.test.ftestview_ui"):create(view, 0)
    if view:initView()then
        return view
    end
end

function ftestview:ctor()
    self.blueprint = Drequire("game.blueprint.test.testaaaa_vs"):create(self)
end

function ftestview:initView()
    self.blueprint:onInit()
    return true
end

function ftestview:onEnter()
    self.blueprint:onEnter()
end

function ftestview:onExit()
    self.blueprint:onExit()
end

function ftestview:onTagButton2Click()
    self.blueprint:onTagButton2Click()
end

return ftestview