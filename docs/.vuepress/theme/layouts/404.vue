<template>
  <div class="theme-container">
    <div class="theme-antdocs-content">
      <h1>404 - Not Found</h1>
   <pre style="background-color:white">
(    (  )   )     )
(     )    )   )  )  )  )
      (    )  ))  )      )
        ( ) ( )  ) )      )
        ----------------         )
        \             /     )  ) )
         \           / ----------   
          \         /          /
          /         \         / 
         /           \        \
        /             \        \
       /               \        \
      /                 \        \
      -----------------------------</pre>
      <blockquote>{{ getMsg() }}</blockquote>

      <RouterLink to="/">
        Take me home.
      </RouterLink>
    </div>
  </div>
</template>

<script>
const msgs = [
  `Something went terribly wrong.`,
  `It seems that you have lost your way.`,
  `You found yourself in a dark path`,
  `Try other alternatives.`,
  `This is an unexpected scenario.`
]

export default {
  methods: {
    getMsg () {
      return msgs[Math.floor(Math.random() * msgs.length)]
    }
  }
}
</script>
