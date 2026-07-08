local FunSearchTeamView = class("FunSearchTeamView", Drequire("game.worldCraft.match.SearchTeamView"))

function FunSearchTeamView:create()
    return FunSearchTeamView.new()
end

function FunSearchTeamView:doSearchTeam(nickName)
    self.ctrl:searchTeam(nickName, true)
end

return FunSearchTeamView