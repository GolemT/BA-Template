#import "/lib/deps.typ": *

#let show-footnote = state("show-footnote", (true,))
#let adaptive-footnote(..args) = context if show-footnote.get().last() {
  footnote(..args)
}

#let clean-footnote(it) = context {
  show-footnote.update(stack => (..stack, false))
  it
  show-footnote.update(stack => stack.slice(0, -1))
}

#let count(body, ..args) = {
  let t = if "type" in args.named().keys() { args.named().at("type") } else {
    repr(body.func())
  }
  //let color = if t in colors.keys() { colors.at(t) } else { colors.at("default") }
  let counting = state("counting-" + t, false)
  let wc = state("wc-" + t, 0)
  let _count(body) = {
    show regex("[\p{Han}]|\b[[\w--\p{Han}]'’.,\-]+\b"): it => {
      context if counting.get() {
        it
      } else {
        //show it.text: set text(fill: color)
        wc.update(x => x + 1)
        counting.update(_ => true)
        let out = it
        counting.update(_ => false)
        out
      }
    }
    body
  }
  {
    show: _count
    body
  } 
}

// wraps every library function that wordometer has to ignore because it doesn't see content from non-typst elements
// (well, it sees `content`, but you know what i mean)
#let (acr, acs, acf, acrpl, acrfullpl, display-def, ..acrostiche-wrapped) = (
  (
    acr: acrostiche.acr,
    acrpl: acrostiche.acrpl,
    acrfull: acrostiche.acrfull,
    acrfullpl: acrostiche.acrfullpl,
    acrcap: acrostiche.acrcap,
    acrfullcap: acrostiche.acrfullcap,
    acrf: acrostiche.acrf,
    acrfpl: acrostiche.acrfpl,
    ac: acrostiche.ac,
    acf: acrostiche.acf,
    acfp: acrostiche.acfp,
    acs: acrostiche.acs,
    acsp: acrostiche.acsp,
    display-def: acrostiche.display-def,
  )
    .pairs()
    .map(((k, v)) => (k, (..args) => count(v(..args), type: "acr")))
    .to-dict()
)

#let comment(message) = {
  set text(white)
  rect(fill: blue, radius: 4pt, [Kommentar: #message])
}
#let todo(..args) = dashy.todo(..args, position: "inline")
